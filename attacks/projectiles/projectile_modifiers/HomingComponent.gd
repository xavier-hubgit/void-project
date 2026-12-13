extends ProjectileModifier

class_name HomingComponent
## Steers a projectile's velocity toward a hurtbox, keeping its speed.
## Picks its own target at launch, and once more if that target is lost.

## Radians per second. Higher turns tighter.
@export var turn_rate: float = 2.0
## How far the target search reaches.
@export var search_range: float = 30.0
## Half-angle of the search cone, in degrees.
@export_range(0.0, 180.0) var cone_degrees: float = 30.0
## Cap on overlap results, so a crowd can't make one search expensive.
@export var max_candidates: int = 16
@export_flags_3d_physics var hurtbox_mask: int

var _target: HurtboxComponent
var _shooter: Node3D
var _cone_radians: float
var _query: PhysicsShapeQueryParameters3D


## Built once. Pooled projectiles keep this node, so it's never rebuilt.
func _ready() -> void:
	_cone_radians = deg_to_rad(cone_degrees)
	var sphere: SphereShape3D = SphereShape3D.new()
	sphere.radius = search_range
	_query = PhysicsShapeQueryParameters3D.new()
	_query.shape = sphere
	_query.collision_mask = hurtbox_mask
	_query.collide_with_areas = true
	_query.collide_with_bodies = false


## Runs on every launch, so pooled projectiles never keep the last target.
func begin(start: Vector3, direction: Vector3, hit: HitInfo) -> void:
	_shooter = hit.source
	_target = _find_target(start, direction)


func modify_velocity(velocity: Vector3, position: Vector3, delta: float) -> Vector3:
	var speed: float = velocity.length()
	if speed <= 0.0:
		return velocity
	var current: Vector3 = velocity / speed

	# Lost the target (freed or died): search once, from where we are now.
	if _target != null and not _is_valid(_target):
		_target = _find_target(position, current)
	if _target == null:
		return velocity

	var wanted: Vector3 = (_target.global_position - position).normalized()
	var angle: float = current.angle_to(wanted)
	if angle < 0.001:
		return velocity
	# Turn at most turn_rate * delta radians this frame, never past the target.
	var turned: Vector3 = current.slerp(wanted, minf(1.0, turn_rate * delta / angle))
	return turned * speed


## The hurtbox with the smallest angle to direction, inside the cone.
func _find_target(from: Vector3, direction: Vector3) -> HurtboxComponent:
	_query.transform = Transform3D(Basis.IDENTITY, from)
	var space: PhysicsDirectSpaceState3D = get_viewport().get_world_3d().direct_space_state
	var results: Array[Dictionary] = space.intersect_shape(_query, max_candidates)

	var best: HurtboxComponent = null
	var best_angle: float = _cone_radians
	for result: Dictionary in results:
		var hurtbox: HurtboxComponent = result.collider as HurtboxComponent
		if hurtbox == null or not _is_valid(hurtbox):
			continue
		var angle: float = direction.angle_to(hurtbox.global_position - from)
		if angle < best_angle:
			best_angle = angle
			best = hurtbox
	return best


## Skips freed, dead (monitorable off), and the shooter's own hurtboxes.
func _is_valid(hurtbox: HurtboxComponent) -> bool:
	return is_instance_valid(hurtbox) \
			and hurtbox.monitorable \
			and hurtbox.owner != _shooter
