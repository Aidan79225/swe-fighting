extends Node2D
class_name GameController

signal credits_updated(credits: int)

@onready var level_controller = $LevelController
@onready var hud = $HUD
@onready var shop = $Shop
@onready var player = $Player
@onready var projectile_pool = $ProjectilePool
@onready var camera = $Player/Camera2D

var credits: int = 0
var is_paused: bool = false

func _ready():
	add_to_group("game_controller")
	player.add_to_group("player")
	projectile_pool.add_to_group("projectile_pool")
	player.died.connect(_on_player_died)
	player.health_changed.connect(_on_player_health_changed)
	level_controller.floor_completed.connect(_on_floor_completed)
	level_controller.game_won.connect(_on_game_won)

func _on_player_health_changed(current: int, max: int):
	camera.start_shake(5.0, 0.3)

func _on_player_died():
	$GameOverScreen.show_game_over(credits * 10, 1)

func _on_floor_completed(floor: int):
	hud.update_floor(floor + 1)
	shop.current_credits = credits
	shop.open()

func _on_game_won():
	var victory_screen = load("res://scenes/ui/victory.tscn").instantiate()
	add_child(victory_screen)

func add_credits(amount: int):
	credits += amount
	credits_updated.emit(credits)

func _input(event):
	if event.is_action_pressed("ui_cancel"):
		toggle_pause()

func toggle_pause():
	is_paused = !is_paused
	get_tree().paused = is_paused
