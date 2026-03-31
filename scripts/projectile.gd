extends Area2D
class_name Projectile

enum Owner { PLAYER, ENEMY }

@export var owner_type: Owner = Owner.PLAYER
@export var speed: float = 300.0
@export var damage: int = 1
@export var direction: Vector2 = Vector2.UP
@export var piercing: bool = false
@export var homing: bool = false
@export var explosive: bool = false

var _hit_enemies: Array[Node] = []

func _ready():
	area_entered.connect(_on_area_entered)

func _physics_process(delta):
	position += direction * speed * delta
	var viewport = get_viewport_rect()
	if not viewport.has_point(position):
		queue_free()

func _on_area_entered(area):
	if owner_type == Owner.PLAYER:
		if area is Enemy:
			if not piercing and area in _hit_enemies:
				return
			_hit_enemies.append(area)
			area.take_damage(damage)
			if not piercing:
				queue_free()
	elif owner_type == Owner.ENEMY:
		if area is Player:
			area.take_damage(damage)
			queue_free()
