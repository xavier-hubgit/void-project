extends Node

class_name ProjectilePool
## Level-owned pool of projectiles, one free list per projectile scene.
## Creates projectiles on demand, reuses released ones, and re-parents
## nothing. Does not know what projectiles do once they are launched.

## World geometry plus hurtbox layers. Passed to every projectile.
@export_flags_3d_physics var hit_mask: int
## How many projectiles to build per scene before the level starts.
@export var prewarm_count: int = 8

## projectile_scene -> free projectiles of that scene.
var _free: Dictionary[PackedScene, Array] = {}
## projectile -> the scene it came from, so release() knows which list.
var _scene_of: Dictionary[Projectile, PackedScene] = {}


## Optional. Call once per scene you expect to use, so the first shots
## of a raid don't pay for instantiation.
func prewarm(scene: PackedScene) -> void:
	for _i: int in prewarm_count:
		_release_to_list(_create(scene), scene)


## Step 4 for a slow shot. Returns the projectile, or null if it couldn't spawn.
func spawn(
		hit: HitInfo,
		start: Vector3,
		direction: Vector3,
		attack: AttackData,
		upgrade_component: UpgradeComponent) -> Projectile:
	var scene: PackedScene = attack.projectile_scene
	if scene == null:
		return null # Hitscan-only attack. The weapon shouldn't call this, but be safe.

	var list: Array = _free.get(scene, [])
	var projectile: Projectile
	if list.is_empty():
		projectile = _create(scene)
	else:
		projectile = list.pop_back()
	if projectile == null:
		return null # _create() already pushed an error.

	projectile.launch(hit, start, direction, attack, upgrade_component)
	return projectile

## Called by the projectile itself when it hits something or runs out of range.
func release(projectile: Projectile) -> void:
	var scene: PackedScene = _scene_of.get(projectile)
	if scene == null:
		projectile.queue_free() # Not ours. Don't leak it.
		return
	_release_to_list(projectile, scene)


func _create(scene: PackedScene) -> Projectile:
	var projectile: Projectile = scene.instantiate() as Projectile
	if projectile == null:
		push_error("ProjectilePool: scene root is not a Projectile.")
		return null
	add_child(projectile)
	projectile.setup(self, hit_mask)
	_scene_of[projectile] = scene
	return projectile


func _release_to_list(projectile: Projectile, scene: PackedScene) -> void:
	if projectile == null:
		return
	if not _free.has(scene):
		_free[scene] = []
	_free[scene].append(projectile)
