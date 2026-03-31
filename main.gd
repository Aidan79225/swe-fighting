extends Node2D
class_name GameController

signal credits_updated(credits: int)

@onready var player = $Player
var credits: int = 0

func _ready():
	add_to_group("game_controller")
	player.died.connect(_on_player_died)

func _on_player_died():
	$GameOverScreen.show_game_over(credits * 10, 1)

func add_credits(amount: int):
	credits += amount
	credits_updated.emit(credits)
	print("Credits: ", credits)
