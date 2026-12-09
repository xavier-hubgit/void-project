extends Node

class_name WeaponComponent
## Gate, build, fire. Knows nothing about what upgrades do.

@export var shooter: Entity
@export var brain: Brain
@export var upgrade_component: UpgradeComponent
@export var own_hurtbox: HurtboxComponent
@export var muzzle: Marker3D
## World geometry plus hurtbox layers.
@export_flags_3d_physics var hit_mask: int

@export var attack: AttackData
var _weapon: WeaponData
var _loaded_ammo: int = 0
var _pool: ProjectilePool
var _next_fire_ms: int = 0
var _ray_exclude: Array[RID] = []


func _ready() -> void:
	_ray_exclude = [shooter.get_rid(), own_hurtbox.get_rid()]
	set_physics_process(false) # Nothing equipped yet.


## Runtime-spawned dependency, so setup() rather than @export.
func setup(pool: ProjectilePool) -> void:
	_pool = pool


func equip(stack: ItemStack) -> void:
	_stack = stack
	_weapon = stack.item_data as WeaponData
	set_physics_process(_weapon != null)


func _physics_process(_delta: float) -> void:
	if brain.wants_fire:
		_try_fire()


func _try_fire() -> void:
	# Step 2: gate.
	var now: int = Time.get_ticks_msec()
	if now < _next_fire_ms or _stack.loaded_ammo <= 0:
		return
	# 1000 miliseconds is a second. so this lets fire_rate be shots per second
	_next_fire_ms = now + int(_weapon.fire_rate * 1000.0)
	_stack.loaded_ammo -= _weapon.ammo_cost

	# Step 2: build.
	var attack: AttackData = _weapon.attack
	var origin: Vector3 = muzzle.global_position
	var direction: Vector3 = (brain.aim_point - origin).normalized()
	var hit: HitInfo = HitInfo.new(
			attack.damage,
			direction * attack.knockback_force,
			attack.proc_coefficient,
			shooter)

	# Step 3: fire-time pass.
	upgrade_component.modify_hit(hit)

	# Step 4: hitscan first, projectile on a miss.
	var projectile_start: Vector3 = origin
	if attack.hitscan_range > 0.0:
		var end: Vector3 = origin + direction * attack.hitscan_range
		var result: Dictionary = _raycast(origin, end)
		if not result.is_empty():
			_deliver(hit, result)
			return
		projectile_start = end
	_pool.spawn(hit, projectile_start, direction, attack, upgrade_component, )


func _raycast(from: Vector3, to: Vector3) -> Dictionary:
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(
			from, to, hit_mask, _ray_exclude)
	query.collide_with_areas = true
	return shooter.get_world_3d().direct_space_state.intersect_ray(query)


## Step 5 and 6 for hitscan. Ranged attacks skip the hostility check.
func _deliver(hit: HitInfo, result: Dictionary) -> void:
	hit.hit_position = result.position
	var hurtbox: HurtboxComponent = result.collider as HurtboxComponent
	if hurtbox == null:
		return # Hit world geometry. Impact effects go here later.
	var target: Node3D = hurtbox.owner as Node3D
	upgrade_component.land_hit(hit, target)
	hurtbox.receive_hit(hit)
