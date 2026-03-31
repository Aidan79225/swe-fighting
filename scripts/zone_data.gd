class_name ZoneData extends Resource

@export var zone_name: String
@export var background_color: Color
@export var enemy_composition: Dictionary
@export var spawn_rate: float
@export var has_boss: bool
@export var boss_scene: PackedScene
@export var special_hazards: Array[String]

enum ZoneType {
	ASTEROID_FIELD,
	SPACE_STATION,
	NEBULA,
	ENEMY_FLEET,
	ALIEN_RUINS,
	VOID,
	PIRATE_BASE,
	MILITARY_OUTPOST,
	CORE,
	SECRET_ZONE,
	FINAL_BOSS
}

func get_zone_by_index(index: int) -> ZoneData:
	if index == 11:
		return create_final_boss()
	match index % 10:
		0: return create_asteroid_field()
		1: return create_space_station()
		2: return create_nebula()
		3: return create_enemy_fleet()
		4: return create_alien_ruins()
		5: return create_void()
		6: return create_pirate_base()
		7: return create_military_outpost()
		8: return create_core()
		9: return create_secret_zone()
	return create_asteroid_field()

func create_asteroid_field() -> ZoneData:
	var zone = ZoneData.new()
	zone.zone_name = "Asteroid Field"
	zone.background_color = Color(0.2, 0.15, 0.1)
	zone.enemy_composition = { "grunt": 0.7, "shooter": 0.2, "chaser": 0.1 }
	zone.spawn_rate = 1.5
	zone.has_boss = false
	return zone

func create_space_station() -> ZoneData:
	var zone = ZoneData.new()
	zone.zone_name = "Space Station"
	zone.background_color = Color(0.3, 0.3, 0.35)
	zone.enemy_composition = { "grunt": 0.3, "shooter": 0.5, "turret": 0.2 }
	zone.spawn_rate = 1.2
	zone.has_boss = false
	return zone

func create_nebula() -> ZoneData:
	var zone = ZoneData.new()
	zone.zone_name = "Nebula"
	zone.background_color = Color(0.4, 0.2, 0.5)
	zone.enemy_composition = { "chaser": 0.4, "grunt": 0.4, "shooter": 0.2 }
	zone.spawn_rate = 1.8
	zone.has_boss = false
	zone.special_hazards = ["visibility_reduced"]
	return zone

func create_enemy_fleet() -> ZoneData:
	var zone = ZoneData.new()
	zone.zone_name = "Enemy Fleet"
	zone.background_color = Color(0.15, 0.2, 0.3)
	zone.enemy_composition = { "shooter": 0.4, "grunt": 0.3, "carrier": 0.3 }
	zone.spawn_rate = 1.0
	zone.has_boss = false
	return zone

func create_alien_ruins() -> ZoneData:
	var zone = ZoneData.new()
	zone.zone_name = "Alien Ruins"
	zone.background_color = Color(0.2, 0.4, 0.3)
	zone.enemy_composition = { "grunt": 0.5, "chaser": 0.3, "shooter": 0.2 }
	zone.spawn_rate = 1.3
	zone.has_boss = false
	zone.special_hazards = ["ancient_traps"]
	return zone

func create_void() -> ZoneData:
	var zone = ZoneData.new()
	zone.zone_name = "The Void"
	zone.background_color = Color(0.05, 0.05, 0.1)
	zone.enemy_composition = { "chaser": 0.6, "grunt": 0.3, "shooter": 0.1 }
	zone.spawn_rate = 2.0
	zone.has_boss = false
	zone.special_hazards = ["gravity_anomalies"]
	return zone

func create_pirate_base() -> ZoneData:
	var zone = ZoneData.new()
	zone.zone_name = "Pirate Base"
	zone.background_color = Color(0.3, 0.15, 0.1)
	zone.enemy_composition = { "grunt": 0.4, "shooter": 0.4, "bomber": 0.2 }
	zone.spawn_rate = 1.4
	zone.has_boss = true
	return zone

func create_military_outpost() -> ZoneData:
	var zone = ZoneData.new()
	zone.zone_name = "Military Outpost"
	zone.background_color = Color(0.25, 0.25, 0.3)
	zone.enemy_composition = { "shooter": 0.3, "turret": 0.3, "grunt": 0.4 }
	zone.spawn_rate = 1.1
	zone.has_boss = true
	return zone

func create_core() -> ZoneData:
	var zone = ZoneData.new()
	zone.zone_name = "The Core"
	zone.background_color = Color(0.4, 0.1, 0.1)
	zone.enemy_composition = { "elite_grunt": 0.3, "shooter": 0.4, "chaser": 0.3 }
	zone.spawn_rate = 0.9
	zone.has_boss = true
	return zone

func create_secret_zone() -> ZoneData:
	var zone = ZoneData.new()
	zone.zone_name = "Secret Zone"
	zone.background_color = Color(0.1, 0.0, 0.2)
	zone.enemy_composition = { "shadow": 0.5, "grunt": 0.3, "shooter": 0.2 }
	zone.spawn_rate = 2.2
	zone.has_boss = true
	zone.special_hazards = ["darkness"]
	return zone

func create_final_boss() -> ZoneData:
	var zone = ZoneData.new()
	zone.zone_name = "Final Boss"
	zone.background_color = Color(0.5, 0.0, 0.0)
	zone.enemy_composition = {}
	zone.spawn_rate = 0.0
	zone.has_boss = true
	return zone