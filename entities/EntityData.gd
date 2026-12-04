extends Resource

class_name EntityData

@export_category("identification")
@export var scene: PackedScene
@export var name: String

@export_category("movement")
@export var speed: float
@export var jump_force: float
@export var climb_speed: float

@export_category("combat")
@export var health: float
@export var proc_coefficient: float
