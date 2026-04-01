extends ProgressBar

const MAX_HEALTH = 100

var player = null

func _ready():
	max_value = MAX_HEALTH
	value = MAX_HEALTH
	await get_tree().process_frame
	player = get_tree().get_first_node_in_group("player")
	if player:
		player.health_changed.connect(_on_player_health_changed)

func _on_player_health_changed(new_health):
	value = new_health
