extends Node
class_name LevelController

signal floor_completed(floor: int)
signal boss_spawned(boss: Node)
signal game_won()

@export var total_floors: int = 12
var current_floor: int = 1
var current_zone: ZoneData
var is_boss_level: bool = false

func _ready():
	start_floor(1)

func start_floor(floor_num: int):
	current_floor = floor_num
	current_zone = ZoneData.new().get_zone_by_index(floor_num)
	is_boss_level = current_zone.has_boss or floor_num == total_floors
	
	if is_boss_level:
		spawn_boss()
	else:
		start_normal_waves()

func start_normal_waves():
	var spawner = get_tree().get_first_node_in_group("enemy_spawner")
	spawner.setup_for_zone(current_zone)

func spawn_boss():
	if current_zone.boss_scene:
		var boss = current_zone.boss_scene.instantiate()
		boss.position = Vector2(160, 50)
		add_child(boss)
		boss.died.connect(_on_boss_died)
		boss_spawned.emit(boss)

func _on_boss_died():
	floor_completed.emit(current_floor)
	if current_floor >= total_floors:
		game_won.emit()
	else:
		show_shop()
		await shop_closed
		start_floor(current_floor + 1)

var shop_closed: bool = false

func show_shop():
	var shop = get_tree().get_first_node_in_group("shop")
	shop.open()
	await shop.closed
	shop_closed = true