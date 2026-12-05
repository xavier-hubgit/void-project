extends Node

class_name MovementComponent
## takes forces from other nodes and sums them into a velocity

var _forces: Dictionary[StringName, Vector3] = {}

func set_force(force_name: StringName, force_value: Vector3) -> void:
	_forces[force_name] = force_value

func remove_force(force_name: StringName) -> void:
	_forces.erase(force_name)

func get_velocity() -> Vector3:
	var total: Vector3 = Vector3.ZERO
	for force_name: StringName in _forces:
		total += _forces[force_name]
	return total
