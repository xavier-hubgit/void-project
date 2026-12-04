extends Node

class_name HealthComponent

var max_health: float 
var current_health: float

signal damaged (damage_taken: float, damaged_health_componet: HealthComponent)
signal died

func _ready() -> void:
	current_health = max_health

func damage(attack: AttackData):
	current_health -= attack.damage
	damaged.emit(attack.damage, self)
	if current_health <= 0:
		died.emit()
