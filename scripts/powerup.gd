# scripts/powerup.gd
extends Area2D
class_name PowerUp

enum Type { CREDITS, HEALTH, SHIELD, SPEED, WEAPON, SPECIAL, ARTIFACT }
enum Rarity { COMMON, UNCOMMON, RARE, LEGENDARY }

@export var power_type: Type
@export var rarity: Rarity
@export var value: int = 10

func _ready():
	area_entered.connect(_on_collected)

func _physics_process(delta):
	position.y += 30 * delta

func _on_collected(area):
	if area is Player:
		apply_effect(area)
		queue_free()

func apply_effect(player: Player):
	match power_type:
		Type.CREDITS:
			var game = get_tree().get_first_node_in_group("game_controller")
			game.add_credits(value)
		Type.HEALTH:
			player.heal(1)
		Type.SPEED:
			player.apply_speed_boost(value)
		Type.WEAPON:
			var weapon = get_random_weapon()
			player.weapon_system.change_weapon(weapon)
		Type.SPECIAL:
			player.activate_special(value)

func get_random_weapon() -> WeaponData:
	var types = [0, 1, 2, 3]
	var selected = types[randi() % types.size()]
	var data = WeaponData.new()
	data.weapon_type = selected
	return data