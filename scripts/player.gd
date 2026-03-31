extends CharacterBody2D

const SPEED = 400.0
const BULLET_SPEED = 800.0
const BULLET_SCENE = preload("res://scenes/bullet.tscn")

var shoot_direction = Vector2(1, 0)
var is_shooting = false

func _ready():
	position = Vector2(200, 300)

func _physics_process(delta):
	var direction = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	velocity = direction * SPEED
	move_and_slide()
	
	var viewport_rect = get_viewport_rect()
	var margin = 50
	var ui_height = 150
	position.x = clamp(position.x, margin, viewport_rect.size.x - margin)
	position.y = clamp(position.y, margin, viewport_rect.size.y - margin - ui_height)
	
	if is_shooting:
		shoot()

func _input(event):
	if event.is_action_pressed("ui_accept") or event.is_action_pressed("shoot"):
		is_shooting = true
	if event.is_action_released("ui_accept") or event.is_action_released("shoot"):
		is_shooting = false

func shoot():
	var bullet = BULLET_SCENE.instantiate()
	bullet.position = position + Vector2(30, 0)
	bullet.velocity = Vector2(BULLET_SPEED, 0)
	get_parent().add_child(bullet)
