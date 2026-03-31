# scripts/shop.gd
extends CanvasLayer
class_name Shop

signal closed

@onready var items_container = $ItemsContainer
@onready var credits_label = $CreditsLabel

var current_credits: int = 0
var player: Player

func _ready():
	add_to_group("shop")
	visible = false
	
	var close_button = $Panel/CloseButton
	close_button.pressed.connect(close)

func open():
	visible = true
	player = get_tree().get_first_node_in_group("player")
	var game_controller = get_tree().get_first_node_in_group("game_controller")
	current_credits = game_controller.credits
	update_credits_display()
	generate_items()

func close():
	var game_controller = get_tree().get_first_node_in_group("game_controller")
	game_controller.credits = current_credits
	visible = false
	closed.emit()

func update_credits_display():
	credits_label.text = "Credits: %d" % current_credits

func generate_items():
	for child in items_container.get_children():
		child.queue_free()
	
	var upgrades = [
		{"name": "Fire Rate", "cost": 100, "type": "fire_rate"},
		{"name": "Damage", "cost": 150, "type": "damage"},
		{"name": "Shield", "cost": 200, "type": "health"},
		{"name": "Speed", "cost": 75, "type": "speed"},
	]
	
	for item in upgrades:
		create_item_button(item)

func create_item_button(item_data: Dictionary):
	var button = Button.new()
	button.text = "%s - %d credits" % [item_data.name, item_data.cost]
	button.pressed.connect(func(): purchase_item(item_data))
	items_container.add_child(button)

func purchase_item(item_data: Dictionary):
	if current_credits >= item_data.cost:
		current_credits -= item_data.cost
		apply_upgrade(item_data.type)
		update_credits_display()

func apply_upgrade(type: String):
	match type:
		"fire_rate":
			player.weapon_system.current_weapon.fire_rate *= 0.9
		"damage":
			player.weapon_system.upgrade_weapon()
		"health":
			player.max_health += 1
			player.current_health = player.max_health
		"speed":
			player.speed += 20
