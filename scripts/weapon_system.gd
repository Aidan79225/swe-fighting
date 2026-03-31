# scripts/weapon_system.gd
extends Node
class_name WeaponSystem

@export var current_weapon: WeaponData
var fire_timer: float = 0.0

func _ready():
	if current_weapon == null:
		current_weapon = create_default_weapon()

func _process(delta):
	fire_timer -= delta
	if Input.is_action_pressed("shoot") and fire_timer <= 0:
		fire()
		fire_timer = current_weapon.fire_rate

func fire():
	var weapon = current_weapon.get_upgraded_data()
	var player = get_parent() as Player
	
	for i in range(weapon.projectile_count):
		var angle = 0.0
		if weapon.projectile_count > 1:
			var spread = weapon.spread_angle
			angle = -spread/2 + (spread / (weapon.projectile_count - 1)) * i
		
		spawn_projectile(player.position, angle, weapon)

func spawn_projectile(start_pos: Vector2, angle: float, weapon: WeaponData):
	var pool = get_tree().get_first_node_in_group("projectile_pool")
	var projectile = pool.get_player_projectile()
	
	projectile.position = start_pos
	projectile.damage = weapon.damage
	projectile.direction = Vector2.UP.rotated(deg_to_rad(angle))
	projectile.piercing = weapon.piercing
	projectile.homing = weapon.homing
	projectile.explosive = weapon.explosive

func create_default_weapon() -> WeaponData:
	var data = WeaponData.new()
	data.weapon_name = "Spread Shot"
	data.weapon_type = 0
	data.fire_rate = 0.2
	data.damage = 1
	data.projectile_count = 3
	data.spread_angle = 30
	return data

func upgrade_weapon():
	if current_weapon.upgrade_level < current_weapon.max_upgrades:
		current_weapon.upgrade_level += 1

func change_weapon(new_weapon: WeaponData):
	current_weapon = new_weapon
	current_weapon.upgrade_level = 0
