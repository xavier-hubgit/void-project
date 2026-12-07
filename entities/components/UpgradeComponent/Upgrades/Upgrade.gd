extends Node

class_name Upgrade
## Base class for every upgrade. Owns its stacks and its own effects.
## Subclasses override the hit hooks and/or the stat hooks they need.

## Lower runs first. Same priority means order doesn't matter.
@export var priority: int = 0
## Id used in HitInfo's chain history. Only needed by chaining effects.
@export var effect_id: StringName

var stacks: int = 1

var _applied_stats: EntityStats
var _applied_stacks: int = 0


## Step 3: fire time, target unknown. Override to change the hit.
func modify_hit(_hit: HitInfo) -> void:
	pass


## Step 5: impact, target known. Override to change the hit or add effects.
func land_hit(_hit: HitInfo, _target: Node3D) -> void:
	pass


## Called by UpgradeComponent. Subclasses override _on_apply_stats instead.
func apply_stats(stats: EntityStats) -> void:
	if _applied_stats != null:
		return
	_applied_stats = stats
	_applied_stacks = stacks
	_on_apply_stats(stats, _applied_stacks)


## Called by UpgradeComponent. Reverses exactly what was applied.
func remove_stats(_stats: EntityStats) -> void:
	if _applied_stats == null:
		return
	_on_remove_stats(_applied_stats, _applied_stacks)
	_applied_stats = null
	_applied_stacks = 0


## Changes the stack count, re-applying stat changes if they are active.
func set_stacks(new_stacks: int) -> void:
	var stats: EntityStats = _applied_stats
	if stats != null:
		remove_stats(stats)
	stacks = new_stacks
	if stats != null:
		apply_stats(stats)


## Override: add this upgrade's stat changes, scaled by stack_count.
func _on_apply_stats(_stats: EntityStats, _stack_count: int) -> void:
	pass


## Override: subtract exactly what _on_apply_stats added.
func _on_remove_stats(_stats: EntityStats, _stack_count: int) -> void:
	pass
