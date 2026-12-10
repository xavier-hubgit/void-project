extends Node

class_name HealthComponent

signal on_damage(hit: HitInfo)
signal on_heal(healed: float)
signal on_overheal()
signal died

var max_health: float = 1.0
var current_health: float = 1.0
var is_dead: bool = false


## Called by the parent after the component is ready.
func initialize(stats: EntityStats) -> void:
	max_health = stats.get_value(stats.MAX_HEALTH)
	current_health = max_health


func damage(hit: HitInfo) -> void:
	if is_dead:
		return
	current_health = current_health - hit.damage
	on_damage.emit(hit)
	if current_health <= 0.0:
		is_dead = true
		died.emit()


func heal(amount: float) -> void:
	current_health += amount
	if current_health > max_health:
		var overheal: float = 0
		overheal = current_health - max_health
		current_health = max_health
		on_overheal.emit(overheal)
	on_heal.emit(amount)
	
		
## Called by the body when the max health stat changes.
## raising it does not heal. Lowering it clamps current health.
func set_max_health(new_max_health: float) -> void:
	if is_dead:
		return
	max_health = new_max_health
	current_health = minf(current_health, max_health)
