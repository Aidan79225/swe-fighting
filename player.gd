extends Area2D
class_name Player

signal health_changed(current: int, max: int)
signal died

@export var speed: float = 200.0
@export var dash_speed: float = 400.0
@export var max_health: int = 3

var velocity: Vector2 = Vector2.ZERO
var current_health: int
var is_invincible: bool = false
var invincible_timer: float = 0.0

func _ready():
	add_to_group("player")
	current_health = max_health
	health_changed.emit(current_health, max_health)

func _physics_process(delta):
	_handle_movement()
	_handle_shooting()
	_handle_invincibility(delta)
	keep_in_bounds()

func _handle_movement():
	velocity = Vector2.ZERO
	if Input.is_action_pressed("move_up"):
		velocity.y = -1
	if Input.is_action_pressed("move_down"):
		velocity.y = 1
	if Input.is_action_pressed("move_left"):
		velocity.x = -1
	if Input.is_action_pressed("move_right"):
		velocity.x = 1
	
	velocity = velocity.normalized() * speed
	position += velocity * delta

func _handle_shooting():
	if Input.is_action_pressed("shoot"):
		pass  # Weapon system will handle this

func _handle_invincibility(delta):
	if is_invincible:
		invincible_timer -= delta
		if invincible_timer <= 0:
			is_invincible = false

func take_damage(amount: int = 1):
	if is_invincible:
		return
	current_health -= amount
	health_changed.emit(current_health, max_health)
	if current_health <= 0:
		died.emit()
	else:
		start_invincibility()

func start_invincibility(duration: float = 1.5):
	is_invincible = true
	invincible_timer = duration

func keep_in_bounds():
	var viewport = get_viewport_rect()
	position.x = clamp(position.x, 0, viewport.size.x)
	position.y = clamp(position.y, 0, viewport.size.y)

func heal(amount: int):
	current_health = min(current_health + amount, max_health)
	health_changed.emit(current_health, max_health)

func apply_speed_boost(amount: float):
	speed += amount

func activate_special(type: int):
	pass  # Implement special power-up effects
