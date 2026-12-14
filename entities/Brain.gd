extends Node

class_name Brain
## Base class for anything that controls a body. Subclasses write intent
## into these fields; the body and its components read them.
## A brain never moves, shoots, or damages anything itself.

## World-space direction the body wants to walk. Length 0 to 1.
var move_dir: Vector3 = Vector3.ZERO
var wants_jump: bool = false
var wants_sprint: bool = false
var wants_fire: bool = false

## World-space point the body wants to shoot at.
var aim_point: Vector3 = Vector3.ZERO

func _ready() -> void:
	# Runs before the body each physics frame, so the body reads fresh intent.
	process_physics_priority = -1

## Called by the body when it takes a hit. Override to react
## (flinch, become suspicious, switch to Chase).
func on_damaged(_hit: HitInfo) -> void:
	pass


## Called by the body on death. Clears intent so a corpse can't keep acting.
func on_died() -> void:
	move_dir = Vector3.ZERO
	wants_jump = false
	wants_sprint = false
	wants_fire = false
	set_process(false)
	set_physics_process(false)
