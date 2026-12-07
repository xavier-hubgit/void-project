extends Area3D

class_name HurtboxComponent
## Receives finished hits and forwards them to health. Never modifies a hit.

@export var health_component: HealthComponent

func _ready() -> void:
	health_component.died.connect(_on_died)

## Called by projectiles, hitscan rays, and melee hitboxes.
func receive_hit(hit: HitInfo) -> void:
	health_component.damage(hit)

func _on_died() -> void:
	# Deferred because died can fire in the middle of a physics query.
	set_deferred("monitorable", false)
