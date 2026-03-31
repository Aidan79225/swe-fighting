extends CanvasLayer
class_name HUD

@onready var health_bar = $HealthBar
@onready var credits_label = $CreditsLabel
@onready var floor_label = $FloorLabel
@onready var weapon_label = $WeaponLabel
@onready var score_label = $ScoreLabel

func _ready():
	var player = get_tree().get_first_node_in_group("player")
	if player:
		player.health_changed.connect(_on_health_changed)
	
	var game = get_tree().get_first_node_in_group("game_controller")
	if game:
		game.credits_updated.connect(_on_credits_updated)

func _on_health_changed(current: int, max: int):
	health_bar.value = float(current) / max

func _on_credits_updated(credits: int):
	credits_label.text = "Credits: %d" % credits
	score_label.text = "Score: %d" % (credits * 10)

func update_floor(floor: int):
	floor_label.text = "Floor %d" % floor

func update_weapon(weapon_name: String):
	weapon_label.text = weapon_name