extends Node2D
class_name GameController

@onready var player = $Player
var credits: int = 0

func _ready():
	add_to_group("game_controller")
	player.died.connect(_on_player_died)

func _on_player_died():
	print("Game Over")

func add_credits(amount: int):
	credits += amount
	print("Credits: ", credits)
