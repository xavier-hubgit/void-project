extends Node

class_name WeaponComponent
## Gate, build, fire. Owns the loaded magazine.
## Knows nothing about what upgrades do.

## For the HUD, and for the brain to know when to reload.
signal ammo_changed(loaded: int, magazine_size: int)

@export var shooter: Entity
@export var brain: Brain
@export var upgrade_component: UpgradeComponent
@export var own_hurtbox: HurtboxComponent
@export var muzzle: Marker3D
## World geometry plus hurtbox layers.
@export_flags_3d_physics var hit_mask: int

var _weapon: WeaponData
var _loaded_ammo: int = 0
var _pool: ProjectilePool
## Seconds until the next shot. Dips below 0 while firing to keep the rate exact.
var _cooldown: float = 0.0
var _ray_query: PhysicsRayQueryParameters3D


func _ready() -> void:
	# Built once and reused every shot, so nothing is allocated per shot.
	var exclude: Array[RID] = [shooter.get_rid(), own_hurtbox.get_rid()]
	_ray_query = PhysicsRayQueryParameters3D.new()
	_ray_query.collision_mask = hit_mask
	_ray_query.exclude = exclude
	_ray_query.collide_with_areas = true
	set_physics_process(false) # Nothing equipped yet.


## Runtime-spawned dependency, so setup() rather than @export.
func setup(pool: ProjectilePool) -> void:
	_pool = pool


## Called by whatever owns the loadout. Starts empty; reload fills it.
func equip(stack: ItemStack) -> void:
	if _weapon != null:
		push_warning("WeaponComponent: equip() while armed. Call unequip() first or rounds are lost.")
	var weapon: WeaponData = stack.item_data as WeaponData
	var problem: String = _find_data_problem(weapon)
	if problem != "":
		push_warning("WeaponComponent: %s is not usable: %s" % [stack.item_data, problem])
		return
	
	_weapon = weapon
	_loaded_ammo = 0
	_cooldown = 0.0
	ammo_changed.emit(_loaded_ammo, _weapon.magazine_size)
	set_physics_process(true)


## Returns the rounds left in the magazine so the caller can put them back.
func unequip() -> int:
	var leftover: int = _loaded_ammo
	_weapon = null
	_loaded_ammo = 0
	set_physics_process(false)
	ammo_changed.emit(0, 0)
	return leftover


## Called by reload logic. Loads what fits and returns the rounds that didn't.
func load_ammo(amount: int) -> int:
	if _weapon == null:
		return amount
	var space: int = maxi(_weapon.magazine_size - _loaded_ammo, 0)
	var loaded: int = mini(amount, space)
	_loaded_ammo += loaded
	if loaded > 0:
		ammo_changed.emit(_loaded_ammo, _weapon.magazine_size)
	return amount - loaded


func _physics_process(delta: float) -> void:
	_cooldown -= delta
	if _cooldown > 0.0:
		return
	# Step 2: gate.
	if brain.wants_fire and _loaded_ammo >= _weapon.ammo_cost:
		_fire()
		# Adding (not setting) keeps the leftover fraction, so the rate stays exact.
		_cooldown += 1.0 / _weapon.fire_rate
	else:
		_cooldown = 0.0 # Not firing, so don't bank shots for a burst later.


func _fire() -> void:
	_loaded_ammo -= _weapon.ammo_cost
	ammo_changed.emit(_loaded_ammo, _weapon.magazine_size)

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
	# Hitscan-only weapons have no projectile, so a miss ends here.
	if attack.projectile_scene == null:
		return
	_pool.spawn(hit, projectile_start, direction, attack, upgrade_component)


func _raycast(from: Vector3, to: Vector3) -> Dictionary:
	_ray_query.from = from
	_ray_query.to = to
	return shooter.get_world_3d().direct_space_state.intersect_ray(_ray_query)


## Steps 5 and 6 for hitscan. Ranged attacks skip the hostility check.
func _deliver(hit: HitInfo, result: Dictionary) -> void:
	hit.hit_position = result.position
	var hurtbox: HurtboxComponent = result.collider as HurtboxComponent
	if hurtbox == null:
		return # Hit world geometry. Impact effects go here later.
	var target: Node3D = hurtbox.owner as Node3D
	upgrade_component.land_hit(hit, target)
	hurtbox.receive_hit(hit)
	
## Returns "" if the data can fire, otherwise what's wrong. Runs once per equip, so it's free.
func _find_data_problem(weapon: WeaponData) -> String:
	if weapon == null:
		return "not a WeaponData"
	if weapon.attack == null:
		return "no attack"
	if weapon.fire_rate <= 0.0:
		return "fire_rate is 0"
	if weapon.magazine_size < weapon.ammo_cost or weapon.magazine_size <= 0:
		return "magazine_size can't hold one shot"
	var attack: AttackData = weapon.attack
	if attack.hitscan_range <= 0.0 and attack.projectile_scene == null:
		return "no hitscan_range and no projectile_scene, so it can't hit anything"
	if attack.projectile_scene != null and (attack.projectile_speed <= 0.0 or attack.max_range <= 0.0):
		return "projectile needs projectile_speed and max_range"
	return ""
