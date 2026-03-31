extends Node

var player_projectiles: Array[Projectile] = []
var enemy_projectiles: Array[Projectile] = []

@onready var projectile_scene = preload("res://projectile.tscn")

func get_player_projectile() -> Projectile:
	var proj = projectile_scene.instantiate()
	proj.owner_type = Projectile.Owner.PLAYER
	player_projectiles.append(proj)
	add_child(proj)
	return proj

func get_enemy_projectile() -> Projectile:
	var proj = projectile_scene.instantiate()
	proj.owner_type = Projectile.Owner.ENEMY
	enemy_projectiles.append(proj)
	add_child(proj)
	return proj

func _process(_delta):
	_cleanup_projectiles(player_projectiles)
	_cleanup_projectiles(enemy_projectiles)

func _cleanup_projectiles(projectiles: Array):
	for i in range(projectiles.size() - 1, -1, -1):
		if not is_instance_valid(projectiles[i]):
			projectiles.remove_at(i)