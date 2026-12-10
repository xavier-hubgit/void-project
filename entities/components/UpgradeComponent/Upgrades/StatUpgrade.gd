extends Upgrade

class_name StatUpgrade
## Changes one stat while active. Used for gear risk and simple stat bonuses.
## Touches no hits.

## Must match a constant in EntityStats (&"risk", &"max_health", ...).
@export var stat: StringName
## Added to the stat once per stack.
@export var flat: float = 0.0
## 1.1 means +10%. Each stack adds the bonus again, so 2 stacks give 1.2.
@export var multiplier: float = 1.0


func _on_apply_stats(stats: EntityStats, stack_count: int) -> void:
	# Never below zero, so a stacked penalty can't flip a stat negative.
	var total_multiplier: float = maxf(1.0 + (multiplier - 1.0) * stack_count, 0.0)
	stats.add_modifier(stat, self, flat * stack_count, total_multiplier)


func _on_remove_stats(stats: EntityStats, _stack_count: int) -> void:
	stats.remove_modifier(stat, self)
