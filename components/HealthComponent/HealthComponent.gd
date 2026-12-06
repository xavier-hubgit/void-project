extends Node

class_name HealthComponent

signal damaged(hit: HitInfo)
signal died

var max_health: float = 1.0
var current_health: float = 1.0
var is_dead: bool = false

## Called by the parent after the component is ready.
func initialize(new_max_health: float) -> void:
	max_health = new_max_health
	current_health = new_max_health

func damage(attack: AttackData) -> void:
	if is_dead:
		return
	current_health = current_health - attack.damage
	damaged.emit(attack.damage, self)
	if current_health <= 0.0:
		is_dead = true
		died.emit()
