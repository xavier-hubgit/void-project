extends CharacterBody3D

class_name Entity
## The body. Builds stats, wires components, applies velocity.
## Holds no gameplay rules.

@export var entity_data: EntityData
@export var brain: Brain
@export var health_component: HealthComponent
@export var movement_component: MovementComponent
@export var upgrade_component: UpgradeComponent

var stats: EntityStats


func _ready() -> void:
	stats = EntityStats.new(entity_data)
	stats.changed.connect(_on_stat_changed)

	health_component.initialize(stats.get_value(EntityStats.MAX_HEALTH))
	movement_component.initialize(
			stats.get_value(EntityStats.SPEED),
			stats.get_value(EntityStats.JUMP_FORCE))
	upgrade_component.initialize(stats)

	health_component.damaged.connect(_on_damaged)
	health_component.died.connect(_on_died)


func _physics_process(delta: float) -> void:
	velocity = movement_component.compute_velocity(
			velocity,
			brain.move_dir,
			brain.wants_jump,
			is_on_floor(),
			delta)
	move_and_slide()


func _on_stat_changed(stat: StringName) -> void:
	match stat:
		EntityStats.MAX_HEALTH:
			health_component.set_max_health(stats.get_value(stat))


func _on_damaged(hit: HitInfo) -> void:
	movement_component.apply_knockback(hit.knockback)


func _on_died() -> void:
	# The ragdoll takes over, so stop driving the body.
	set_physics_process(false)
