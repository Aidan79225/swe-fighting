extends Area2D
class_name Enemy

signal died(points: int, drops: Array)

@export var health: int = 1
@export var points: int = 10
@export var speed: float = 50.0
@export var movement_pattern: int = 0  # 0=down, 1=sine, 2=chase

var velocity: Vector2 = Vector2.DOWN
var amplitude: float = 50.0
var frequency: float = 2.0
var time_elapsed: float = 0.0

enum DropType { NONE, CREDITS, HEALTH, WEAPON, SPECIAL, ARTIFACT }
var drops: Array[DropType] = []
var rarity: int = 0

func _ready():
	area_entered.connect(_on_area_entered)
	add_to_group("enemy")

func _physics_process(delta):
	time_elapsed += delta
	match movement_pattern:
		0: position += velocity * speed * delta
		1: position.y += speed * delta; position.x += sin(time_elapsed * frequency) * amplitude * delta
		2: move_toward_player(delta)
	
	check_out_of_bounds()

func move_toward_player(delta):
	var player = get_tree().get_first_node_in_group("player")
	if player:
		var dir = (player.position - position).normalized()
		position += dir * speed * delta

func take_damage(amount: int):
	health -= amount
	if health <= 0:
		die()

func die():
	spawn_explosion()
	var drop_roll = randf()
	var drop_chance = 0.3
	if rarity >= 2:
		drop_chance = 0.8
	
	if drop_roll < drop_chance:
		spawn_powerup()
	died.emit(points, drops)
	queue_free()

func spawn_explosion():
	var particles = GPUParticles2D.new()
	particles.amount = 10
	particles.one_shot = true
	particles.explosiveness = 1.0
	particles.position = position
	add_child(particles)
	particles.emitting = true
	await particles.finished
	particles.queue_free()

func spawn_powerup():
	var powerup_scene = preload("res://scenes/powerup.tscn")
	var instance = powerup_scene.instantiate()
	instance.position = position
	instance.rarity = determine_rarity()
	add_child(instance)

func determine_rarity() -> int:
	var roll = randf()
	if roll < 0.01: return 3  # LEGENDARY
	if roll < 0.1: return 2   # RARE
	if roll < 0.3: return 1  # UNCOMMON
	return 0  # COMMON

func check_out_of_bounds():
	var viewport = get_viewport_rect()
	if position.y > viewport.size.y + 50:
		queue_free()

func _on_area_entered(area):
	if area is Player:
		area.take_damage(1)
		die()
