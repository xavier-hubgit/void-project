extends ItemData

class_name WeaponData

@export_category("combat")
@export var damage: float
@export var fire_rate: float
@export var ammo_cost: int
@export var max_range: float = 5000
@export var knockback_force: float
@export var knockback_duration: float = 0.5
@export var proc_coefficient: float = 1.0
@export var risk: float
