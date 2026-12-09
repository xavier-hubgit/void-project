extends Node

class_name ProjectileModifier
## Base for projectile add-ons (homing, gravity). Only edits velocity.
## Does not cast, hit, or talk to other modifiers.


## Called by Projectile on every launch. Pooled projectiles are reused,
## so override this to reset any per-shot state. target may be null.
func begin(_target: Node3D) -> void:
	pass


## Called by Projectile each physics frame, before the step.
## Return the new velocity. The default changes nothing.
func modify_velocity(velocity: Vector3, _position: Vector3, _delta: float) -> Vector3:
	return velocity
