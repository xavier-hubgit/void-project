extends Node

class_name HealthComponent

signal damaged(damage_taken: float, damaged_health_component: HealthComponent)
signal died

var max_health: float = 1.0
var current_health: float = 1.0
var _is_dead: bool = false

## Called by the parent (call down) after the component is ready.
func initialize(new_max_health: float) -> void:
	max_health = new_max_health
	current_health = new_max_health
	_is_dead = false

func damage(attack: AttackData) -> void:
	if _is_dead:
		return
	current_health = current_health - attack.damage
	damaged.emit(attack.damage, self)
	if current_health <= 0.0:
		_is_dead = true
		died.emit()
