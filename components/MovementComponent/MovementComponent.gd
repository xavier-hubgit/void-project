extends Node

class_name MovementComponent
## takes forces from other nodes and translates them into movement

var body: CharacterBody3D
var acting_forces: Dictionary[String, Vector3]
var final_velocity: Vector3

func _physics_process(_delta: float) -> void:
	# sets final velocity equal to all the acting forces 
	final_velocity = acting_forces.values().reduce(sum)
	body.velocity = final_velocity
	body.move_and_slide()	

func sum(accum, number):
	return accum + number

func remove_force(force):
	acting_forces.erase(force)

func move(force: String, force_value: Vector3):
	acting_forces[force] = force_value
