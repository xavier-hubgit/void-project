extends RefCounted

class_name EntityStats
## Runtime stats for one entity. Base values come from EntityData and are
## never changed. Components read final values from here, never EntityData.

signal changed(stat: StringName)

const MAX_HEALTH: StringName = &"max_health"
const SPEED: StringName = &"speed"
const JUMP_FORCE: StringName = &"jump_force"
const CLIMB_SPEED: StringName = &"climb_speed"

var _base: Dictionary[StringName, float] = {}
var _final: Dictionary[StringName, float] = {}
## stat -> { source: Vector2(flat, multiplier) }
var _modifiers: Dictionary[StringName, Dictionary] = {}


## called by the entity
func _init(data: EntityData) -> void:
	_base[MAX_HEALTH] = data.health
	_base[SPEED] = data.speed
	_base[JUMP_FORCE] = data.jump_force
	_base[CLIMB_SPEED] = data.climb_speed
	for stat: StringName in _base:
		_final[stat] = _base[stat]
		_modifiers[stat] = {}


func get_value(stat: StringName) -> float:
	return _final[stat]


## One modifier per source per stat. Calling again with the same source replaces it.
func add_modifier(
		stat: StringName,
		source: Object,
		flat: float = 0.0,
		multiplier: float = 1.0) -> void:
	if not _base.has(stat):
		push_warning("EntityStats: unknown stat %s" % stat)
		return
	var mods: Dictionary = _modifiers[stat]
	mods[source] = Vector2(flat, multiplier)
	_recalculate(stat)


func remove_modifier(stat: StringName, source: Object) -> void:
	if not _base.has(stat):
		return
	var mods: Dictionary = _modifiers[stat]
	if mods.erase(source):
		_recalculate(stat)


## final = (base + all flat bonuses) * all multipliers
func _recalculate(stat: StringName) -> void:
	var mods: Dictionary = _modifiers[stat]
	var flat_sum: float = 0.0
	var multiplier_product: float = 1.0
	for source: Object in mods:
		var modifier: Vector2 = mods[source]
		flat_sum += modifier.x
		multiplier_product *= modifier.y

	var new_value: float = (_base[stat] + flat_sum) * multiplier_product
	if is_equal_approx(new_value, _final[stat]):
		return
	_final[stat] = new_value
	changed.emit(stat)
