extends ProjectileModifier

class_name HomingComponent
## Steers a projectile's velocity toward a target, keeping its speed.
## Picks its own target once per launch with a cone check.
## Does nothing if no target is found or the target is gone.

## Radians per second. Higher turns tighter.
@export var turn_rate: float = 2.0
## How far ahead it looks for a target, in meters.
@export var search_range: float = 30.0
## Half the cone's width. 15 means a 30 degree cone.
@export_range(1.0, 90.0) var cone_half_angle_degrees: float = 15.0
## Hurtbox layers only.
@export_flags_3d_physics var target_mask: int
## Caps how many hurtboxes one launch checks.
@export var max_candidates: int = 16

var _target: Node3D
var _query: PhysicsShapeQueryParameters3D
var _cone_half_angle: float


func _ready() -> void:
	# Built once and reused every launch, so nothing is allocated per shot.
	var sphere: SphereShape3D = SphereShape3D.new()
	sphere.radius = search_range
	_query = PhysicsShapeQueryParameters3D.new()
	_query.shape = sphere
	_query.collision_mask = target_mask
	_query.collide_with_areas = true
	_query.collide_with_bodies = false
	_cone_half_angle = deg_to_rad(cone_half_angle_degrees)


## Pooled projectiles are reused, so this picks a fresh target every shot.
func begin(start: Vector3, direction: Vector3, hit: HitInfo) -> void:
	_target = _find_target(start, direction, hit.source)


func modify_velocity(velocity: Vector3, position: Vector3, delta: float) -> Vector3:
	# The target can die mid-flight, so check it every frame.
	if not is_instance_valid(_target):
		return velocity
	var speed: float = velocity.length()
	if speed <= 0.0:
		return velocity

	var current: Vector3 = velocity / speed
	var wanted: Vector3 = (_target.global_position - position).normalized()
	var angle: float = current.angle_to(wanted)
	if angle < 0.001:
		return velocity
	# Turn at most turn_rate * delta radians this frame, never past the target.
	var turned: Vector3 = current.slerp(wanted, minf(1.0, turn_rate * delta / angle))
	return turned * speed


## Smallest angle to the shot direction wins. Skips the shooter and dead hurtboxes.
func _find_target(start: Vector3, direction: Vector3, source: Node) -> Node3D:
	_query.transform = Transform3D(Basis.IDENTITY, start)
	var space: PhysicsDirectSpaceState3D = get_viewport().world_3d.direct_space_state
	var results: Array[Dictionary] = space.intersect_shape(_query, max_candidates)

	var best: Node3D = null
	var best_angle: float = _cone_half_angle
	for result: Dictionary in results:
		var hurtbox: HurtboxComponent = result.collider as HurtboxComponent
		if hurtbox == null or hurtbox.owner == source or not hurtbox.monitorable:
			continue
		var angle: float = direction.angle_to(hurtbox.global_position - start)
		if angle < best_angle:
			best_angle = angle
			best = hurtbox
	return best
