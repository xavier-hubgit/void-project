extends ProjectileModifier

class_name HomingComponent
## Steers a projectile's velocity toward a target, keeping its speed.
## Does nothing if the weapon gave no target or the target is gone.

## Radians per second. Higher turns tighter.
@export var turn_rate: float = 2.0

var _target: Node3D


## Pooled projectiles are reused, so this resets the target every shot.
func begin(target: Node3D) -> void:
	_target = target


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
