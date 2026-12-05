extends CharacterBody3D

class_name Entity

@export var entity_data: EntityData
@export var health_component: HealthComponent
@export var movement_component: MovementComponent


func _ready() -> void:
	health_component.initialize(entity_data.health)


func _physics_process(_delta: float) -> void:
	velocity = movement_component.get_velocity()
	move_and_slide()
