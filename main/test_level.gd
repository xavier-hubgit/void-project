extends Node3D
## TEMP: stands in for inventory/loadout until those exist.

@export var pool: ProjectilePool
@export var weapon: WeaponComponent
@export var weapon_data: WeaponData
@export var dummies: Array[Entity] = []


func _ready() -> void:
	# Children are ready before this runs, so every component is initialized.
	pool.prewarm(weapon_data.attack.projectile_scene)
	weapon.setup(pool)
	weapon.equip(ItemStack.new(weapon_data))
	weapon.load_ammo(999)
	weapon.ammo_changed.connect(_on_ammo_changed)
	for dummy: Entity in dummies:
		dummy.health_component.on_damage.connect(_on_dummy_damaged.bind(dummy))
		dummy.health_component.died.connect(_on_dummy_died.bind(dummy))


func _on_ammo_changed(loaded: int, size: int) -> void:
	print("ammo %d/%d" % [loaded, size])


func _on_dummy_damaged(hit: HitInfo, dummy: Entity) -> void:
	print("%s hit for %.1f at %s, hp %.1f" % [dummy.name, hit.damage,
			hit.hit_position, dummy.health_component.current_health])


func _on_dummy_died(dummy: Entity) -> void:
	print("%s died" % dummy.name)
