class_name HitInfo
extends RefCounted
## One per projectile or melee swing. Built at fire time, modified by upgrades,
## then delivered to a HurtboxComponent. Never shared between projectiles.

var damage: float
var knockback: Vector3
var proc_coefficient: float
var source: Node3D
var hit_position: Vector3

## Ids of upgrade effects that already triggered in this chain.
var chain_history: Array[StringName] = []

func _init(
		new_damage: float,
		new_knockback: Vector3,
		new_proc_coefficient: float,
		new_source: Node3D) -> void:
	damage = new_damage
	knockback = new_knockback
	proc_coefficient = new_proc_coefficient
	source = new_source

func mark_chained(effect_id: StringName) -> void:
	chain_history.append(effect_id)

func has_chained(effect_id: StringName) -> bool:
	return chain_history.has(effect_id)
