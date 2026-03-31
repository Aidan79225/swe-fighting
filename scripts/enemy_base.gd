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

enum DropType { NONE, CREDITS, HEALTH, WEAPON, SPECIAL }
var drops: Array[DropType] = []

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
	died.emit(points, drops)
	queue_free()

func check_out_of_bounds():
	var viewport = get_viewport_rect()
	if position.y > viewport.size.y + 50:
		queue_free()

func _on_area_entered(area):
	if area is Player:
		area.take_damage(1)
		die()
