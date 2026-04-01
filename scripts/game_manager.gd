extends Node

var score = 0
var is_game_over = false

const ENEMY_SCENE = preload("res://scenes/enemy.tscn")
const SPAWN_INTERVAL = 2.5

var spawn_timer = 0.0
var spawn_delay = 1.0

func _ready():
	add_to_group("game_manager")

func _process(delta):
	if is_game_over:
		return
	
	spawn_timer += delta
	if spawn_timer >= spawn_delay:
		spawn_timer = 0.0
		spawn_enemy()

func spawn_enemy():
	var viewport_rect = get_viewport().get_visible_rect()
	var spawn_x = viewport_rect.size.x + 50
	var margin = 80
	var ui_height = 150
	var boundary_y = 360
	var max_y = viewport_rect.size.y - margin - ui_height
	var spawn_y = randf_range(boundary_y, max_y)
	
	var enemy = ENEMY_SCENE.instantiate()
	enemy.position = Vector2(spawn_x, spawn_y)
	add_child(enemy)

func add_score(points):
	score += points

func game_over():
	is_game_over = true
	get_tree().paused = true
