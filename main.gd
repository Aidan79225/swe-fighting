extends Node2D

@onready var player = $Player

func _ready():
	player.died.connect(_on_player_died)

func _on_player_died():
	print("Game Over")
