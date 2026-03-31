extends Node

@export var spawn_interval: float = 1.0
@export var max_enemies: int = 20

var timer: float = 0.0
var current_floor: int = 1

func _process(delta):
	timer += delta
	if timer >= spawn_interval:
		timer = 0
		spawn_wave()

func spawn_wave():
	if get_enemy_count() >= max_enemies:
		return
	var enemy = select_enemy_for_floor()
	spawn_enemy(enemy)

func spawn_enemy(enemy_scene: PackedScene):
	var instance = enemy_scene.instantiate()
	instance.position = get_spawn_position()
	add_child(instance)

func get_spawn_position() -> Vector2:
	var viewport = get_viewport_rect()
	var x = randf_range(20, viewport.size.x - 20)
	return Vector2(x, -30)

func select_enemy_for_floor() -> PackedScene:
	return preload("res://scenes/enemies/grunt.tscn")

func get_enemy_count() -> int:
	return get_tree().get_nodes_in_group("enemy").size()
