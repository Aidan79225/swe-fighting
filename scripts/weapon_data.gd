# scripts/weapon_data.gd
class_name WeaponData extends Resource

@export var weapon_name: String
@export var weapon_type: int  # 0=spread, 1=laser, 2=plasma, 3=missile
@export var fire_rate: float = 0.2
@export var damage: int = 1
@export var projectile_count: int = 1
@export var spread_angle: float = 0.0
@export var piercing: bool = false
@export var homing: bool = false
@export var explosive: bool = false

var upgrade_level: int = 0
var max_upgrades: int = 5

func get_upgraded_data() -> WeaponData:
	var upgraded = duplicate()
	upgraded.weapon_name = weapon_name
	upgraded.weapon_type = weapon_type
	upgraded.fire_rate = fire_rate * (1.0 - upgrade_level * 0.1)
	upgraded.damage = damage + upgrade_level
	upgraded.projectile_count = projectile_count + (upgrade_level / 2)
	upgraded.spread_angle = spread_angle + upgrade_level * 5
	upgraded.piercing = piercing or upgrade_level >= 3
	upgraded.homing = homing or upgrade_level >= 4
	upgraded.explosive = explosive or upgrade_level >= 3
	return upgraded
