extends Node

class_name MovementComponent
## Computes the body's velocity each physics frame. The body applies it.
##
## FUTURE CHANGES
## - Acceleration: friction currently controls both stopping and speeding up.
##   If movement feels floaty or snappy, split it into `acceleration` and `friction`.
## - Sprint: the brain already sends `wants_sprint`. Multiply `speed` by a sprint
##   multiplier from EntityStats when it is true.
## - Jump feel: coyote time, jump buffering, and variable jump height all go
##   inside compute_velocity(). Keep them here so the body stays dumb.
## - Climbing (`climb_speed`): give it its own movement state in the movement
##   state machine instead of more if-branches here.
## - Active ragdoll: this component only moves the body's center of mass. The
##   RagdollComponent handles where a hit lands on the limbs. Split the knockback
##   between them so it isn't counted twice, and stop calling compute_velocity()
##   once the ragdoll takes over (on death).
## - Flying or swimming: `move_dir.y` is ignored, and gravity always applies.
##   Either would need a movement mode.

@export var ground_friction: float = 20.0
@export var air_friction: float = 4.0

var _stats: EntityStats

## called by the parent
func initialize(new_stats: EntityStats) -> void:
	_stats = new_stats

var _impulse: Vector3 = Vector3.ZERO
var _gravity: float = float(ProjectSettings.get_setting("physics/3d/default_gravity"))

## Instant shove, added to the velocity on the next physics frame.
func apply_knockback(impulse: Vector3) -> void:
	_impulse += impulse

func compute_velocity(
		current: Vector3,
		move_dir: Vector3,
		wants_jump: bool,
		on_floor: bool,
		delta: float) -> Vector3:
	var velocity: Vector3 = current + _impulse
	_impulse = Vector3.ZERO

	var speed: float = _stats.get_value(EntityStats.SPEED)
	var jump_force: float = _stats.get_value(EntityStats.JUMP_FORCE)
	
	var friction: float = ground_friction if on_floor else air_friction
	var walk: Vector3 = move_dir.limit_length(1.0) * speed
	var target: Vector3 = Vector3(walk.x, velocity.y, walk.z)
	velocity = velocity.move_toward(target, friction * delta)

	if not on_floor:
		velocity.y -= _gravity * delta
	elif wants_jump:
		velocity.y = jump_force
	return velocity
