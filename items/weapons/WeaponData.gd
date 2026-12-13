extends ItemData

class_name WeaponData

@export_category("combat")
@export var attack: AttackData
# fire_rate is attacks per second.
@export_range(0.1, 60.0) var fire_rate: float
@export var magazine_size: int
@export var ammo_cost: int = 1
@export var risk: float
