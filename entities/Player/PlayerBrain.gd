extends Brain

class_name PlayerBrain
## Turns player input into intent. Handles mouse look on the camera rig and
## casts a ray from the screen center to find aim_point.
## Does not move the body, fire, or know which weapon is equipped.

@export var camera: Camera3D
## Turns left and right. A child of the body, which never rotates itself.
@export var yaw_pivot: Node3D
## Tilts up and down. A child of yaw_pivot, with the camera under it.
@export var pitch_pivot: Node3D
## World geometry plus enemy hurtboxes. Leave the player's own layers out
## so the ray from behind the shoulder never hits the player.
@export_flags_3d_physics var aim_mask: int
## How far the aim ray reaches. On a miss, the aim point is the ray's end.
@export var aim_range: float = 200.0
@export var mouse_sensitivity: float = 0.005
@export var min_pitch_degrees: float = -89.0
@export var max_pitch_degrees: float = 89.0

var _ray_query: PhysicsRayQueryParameters3D


func _ready() -> void:
	# Runs before the body each physics frame, so the body reads fresh intent.
	process_physics_priority = -1
	# Built once and reused, so nothing is allocated per frame.
	_ray_query = PhysicsRayQueryParameters3D.new()
	_ray_query.collision_mask = aim_mask
	_ray_query.collide_with_areas = true
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event: InputEvent) -> void:
	var motion: InputEventMouseMotion = event as InputEventMouseMotion
	if motion == null or Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return
	yaw_pivot.rotate_y(-motion.relative.x * mouse_sensitivity)
	pitch_pivot.rotation.x = clampf(
			pitch_pivot.rotation.x - motion.relative.y * mouse_sensitivity,
			deg_to_rad(min_pitch_degrees),
			deg_to_rad(max_pitch_degrees))


func _physics_process(_delta: float) -> void:
	# Walk relative to where the camera faces. yaw_pivot only yaws, so this stays flat.
	var input: Vector2 = Input.get_vector("left", "right", "up", "down")
	var yaw_basis: Basis = yaw_pivot.global_basis
	move_dir = yaw_basis.x * input.x + yaw_basis.z * input.y

	wants_jump = Input.is_action_just_pressed("jump")
	wants_sprint = Input.is_action_pressed("sprint")
	wants_fire = Input.is_action_pressed("fire")

	_update_aim_point()


func _update_aim_point() -> void:
	var from: Vector3 = camera.global_position
	var to: Vector3 = from - camera.global_basis.z * aim_range
	_ray_query.from = from
	_ray_query.to = to
	var result: Dictionary = camera.get_world_3d().direct_space_state.intersect_ray(_ray_query)
	aim_point = to if result.is_empty() else result.position
