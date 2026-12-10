extends Resource

class_name AttackData
## Read-only definition of one attack. Weapons and enemies point at these.

enum Kind { MELEE, RANGED }

@export_category("identification")
@export var Attack_scene: PackedScene

@export_category("combat")
@export var kind: Kind = Kind.RANGED
@export var damage: float
@export var proc_coefficient: float = 1.0
@export var knockback_force: float

@export_category("ranged")
## 0 means skip the raycast and spawn the projectile immediately.
@export var hitscan_range: float
@export var projectile_speed: float
## 0 means don't spawn a projectile after raycasting
@export var max_range: float

## NOTE: these 3 should be on their respective modifiers. 
## most things won't need to know about this stuff

## Radians per second. 0 means it flies straight.
@export var homing_turn_rate: float = 0.0
## 0 means a ray (a point). Above 0 uses a sphere cast.
@export var projectile_radius: float = 0.0
## 0 is a straight line. 1 is normal gravity.
@export var gravity_scale: float = 0.0
