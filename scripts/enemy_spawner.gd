extends Node

@export var spawn_interval: float = 1.0
@export var max_enemies: int = 20

var timer: float = 0.0
var current_floor: int = 1
var current_zone: ZoneData

var enemy_scenes = {
	"grunt": preload("res://scenes/enemies/grunt.tscn"),
	"shooter": preload("res://scenes/enemies/grunt.tscn"),
	"chaser": preload("res://scenes/enemies/grunt.tscn"),
	"turret": preload("res://scenes/enemies/grunt.tscn"),
	"carrier": preload("res://scenes/enemies/grunt.tscn"),
	"bomber": preload("res://scenes/enemies/grunt.tscn"),
	"elite_grunt": preload("res://scenes/enemies/grunt.tscn"),
	"shadow": preload("res://scenes/enemies/grunt.tscn")
}

func _ready():
	add_to_group("enemy_spawner")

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
	if current_zone and current_zone.enemy_composition.size() > 0:
		var types = current_zone.enemy_composition.keys()
		var weights = current_zone.enemy_composition.values()
		var selected_type = types[weighted_random_index(weights)]
		return enemy_scenes.get(selected_type, enemy_scenes["grunt"])
	return preload("res://scenes/enemies/grunt.tscn")

func get_enemy_count() -> int:
	return get_tree().get_nodes_in_group("enemy").size()

func setup_for_zone(zone: ZoneData):
	current_zone = zone
	spawn_interval = zone.spawn_rate
	if zone.enemy_composition.size() > 0:
		var types = zone.enemy_composition.keys()
		var weights = zone.enemy_composition.values()
		var selected_type = types[weighted_random_index(weights)]
		enemy_scenes["current"] = enemy_scenes.get(selected_type, enemy_scenes["grunt"])

func weighted_random_index(weights: Array) -> int:
	var total = 0.0
	for w in weights:
		total += w
	var r = randf() * total
	var cumulative = 0.0
	for i in weights.size():
		cumulative += weights[i]
		if r <= cumulative:
			return i
	return weights.size() - 1
