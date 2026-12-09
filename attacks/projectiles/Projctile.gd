extends Node3D

class_name Projectile
## Base for every projectile. Runs the lifecycle: launch, step, impact,
## release. Subclasses override _cast() to decide how a step collides.
## Modifiers (homing, gravity) nudge the velocity each frame.
## Does not know what upgrades do.

## Authored in the scene. Empty for a plain bullet.
@export var modifiers: Array[ProjectileModifier] = []

var _pool: ProjectilePool
var _hit_mask: int = 0
var _exclude: Array[RID] = []

var _hit: HitInfo
var _upgrade_component: UpgradeComponent
var _velocity: Vector3 = Vector3.ZERO
var _distance_left: float = 0.0


func _ready() -> void:
	set_physics_process(false) # Idle in the pool costs nothing.


## Runtime-spawned dependencies, so setup() rather than @export.
## Called once by the pool when it creates this projectile.
func setup(pool: ProjectilePool, hit_mask: int) -> void:
	_pool = pool
	_hit_mask = hit_mask
	_on_setup()


## Called by the pool each time the projectile is fired.
## homing_target is chosen by the weapon. Null means no target.
func launch(
		hit: HitInfo,
		start: Vector3,
		direction: Vector3,
		attack: AttackData,
		upgrade_component: UpgradeComponent,
		homing_target: Node3D = null) -> void:
	_hit = hit
	_upgrade_component = upgrade_component
	_velocity = direction * attack.projectile_speed
	_distance_left = attack.max_range

	_exclude = []
	var shooter_body: CollisionObject3D = hit.source as CollisionObject3D
	if shooter_body != null:
		_exclude.append(shooter_body.get_rid())

	for modifier: ProjectileModifier in modifiers:
		modifier.begin(homing_target)

	global_position = start
	visible = true
	set_physics_process(true)


func _physics_process(delta: float) -> void:
	for modifier: ProjectileModifier in modifiers:
		_velocity = modifier.modify_velocity(_velocity, global_position, delta)

	var motion: Vector3 = _velocity * delta
	var step: float = motion.length()
	if step > _distance_left:
		motion *= _distance_left / step
		step = _distance_left

	var from: Vector3 = global_position
	var to: Vector3 = from + motion
	var result: Dictionary = _find_hit(from, to)
	if not result.is_empty():
		_impact(result)
		return

	global_position = to
	_distance_left -= step
	if _distance_left <= 0.0:
		_release()


## OVERRIDE: build queries once here (no per-frame allocation).
func _on_setup() -> void:
	pass


## OVERRIDE: cast from -> to, respecting _hit_mask and _exclude.
## Return {} on a miss, or a Dictionary with "position" and "collider".
func _cast(_from: Vector3, _to: Vector3) -> Dictionary:
	push_error("Projectile._cast() must be overridden.")
	return {}


## Skips the shooter's own hurtbox by adding it to _exclude and casting
## again in case of multiple hurtboxes (rare, so the retry is cheap).
func _find_hit(from: Vector3, to: Vector3) -> Dictionary:
	for _attempt: int in 4:
		var result: Dictionary = _cast(from, to)
		var hurtbox: HurtboxComponent = result.get("collider") as HurtboxComponent
		if hurtbox == null or hurtbox.owner != _hit.source:
			return result
		_exclude.append(hurtbox.get_rid())
	return {}


## Steps 5 and 6 for a slow shot. Ranged attacks skip the hostility check.
func _impact(result: Dictionary) -> void:
	_hit.hit_position = result.position
	var hurtbox: HurtboxComponent = result.collider as HurtboxComponent
	if hurtbox != null:
		var target: Node3D = hurtbox.owner as Node3D
		# The shooter may have died mid-flight, taking its upgrades with it.
		if is_instance_valid(_upgrade_component):
			_upgrade_component.land_hit(_hit, target)
		hurtbox.receive_hit(_hit)
	# A world hit lands here too. Impact effects go in later.
	_release()


func _release() -> void:
	set_physics_process(false)
	visible = false
	_hit = null
	_upgrade_component = null
	_pool.release(self)
