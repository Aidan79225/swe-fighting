extends HBoxContainer

const MAX_HEARTS = 3

var player = null

func _ready():
	update_hearts(MAX_HEARTS)
	await get_tree().process_frame
	player = get_tree().get_first_node_in_group("player")
	if player:
		player.health_changed.connect(_on_player_health_changed)

func _on_player_health_changed(new_health):
	update_hearts(new_health)

func update_hearts(current_health):
	for child in get_children():
		child.queue_free()
	
	for i in range(current_health):
		var heart = TextureRect.new()
		heart.texture = load("res://textures/heart.svg")
		heart.custom_minimum_size = Vector2(32, 32)
		add_child(heart)
