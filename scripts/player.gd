extends CharacterBody2D

signal health_changed(new_health)

const SPEED = 400.0
const BULLET_SPEED = 800.0
const BULLET_SCENE = preload("res://scenes/bullet.tscn")

const DASH_SPEED_MULTIPLIER = 2.5
const DASH_DURATION = 0.2
const DASH_COOLDOWN = 2.0

var shoot_direction = Vector2(1, 0)
var is_shooting = false
var is_dashing = false
var dash_cooldown_timer = 0.0
var dash_direction = Vector2.RIGHT

const MAX_HEALTH = 100
var health = MAX_HEALTH
var invulnerable = false
const INVULNERABILITY_DURATION = 1.5
var invulnerability_timer = 0.0

func _ready():
	position = Vector2(200, 300)
	dash_cooldown_timer = 0.0
	add_to_group("player")

func _physics_process(delta):
	if is_dashing:
		_process_dash(delta)
	else:
		_process_normal_movement(delta)
	
	_process_cooldown(delta)
	
	if invulnerable:
		invulnerability_timer -= delta
		if invulnerability_timer <= 0:
			invulnerable = false

func _process_normal_movement(delta):
	var direction = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	
	if direction != Vector2.ZERO:
		dash_direction = direction
	
	velocity = direction * SPEED
	move_and_slide()
	
	_clamp_to_screen()
	
	if is_shooting:
		shoot()

func _process_dash(delta):
	velocity = dash_direction * SPEED * DASH_SPEED_MULTIPLIER
	move_and_slide()
	_clamp_to_screen()

func _process_cooldown(delta):
	if dash_cooldown_timer > 0:
		dash_cooldown_timer -= delta

func _clamp_to_screen():
	var viewport_rect = get_viewport_rect()
	var margin = 50
	var ui_height = 150
	position.x = clamp(position.x, margin, viewport_rect.size.x - margin)
	position.y = clamp(position.y, margin, viewport_rect.size.y - margin - ui_height)

func _input(event):
	if event.is_action_pressed("ui_accept") or event.is_action_pressed("shoot"):
		is_shooting = true
	if event.is_action_released("ui_accept") or event.is_action_released("shoot"):
		is_shooting = false
	
	if event.is_action_pressed("dash") and not is_dashing and dash_cooldown_timer <= 0:
		_start_dash()

func _start_dash():
	is_dashing = true
	dash_cooldown_timer = DASH_COOLDOWN
	
	var direction = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if direction != Vector2.ZERO:
		dash_direction = direction
	else:
		dash_direction = Vector2.RIGHT
	
	await get_tree().create_timer(DASH_DURATION).timeout
	is_dashing = false

func shoot():
	var bullet = BULLET_SCENE.instantiate()
	bullet.position = position + Vector2(30, 0)
	bullet.velocity = Vector2(BULLET_SPEED, 0)
	get_parent().add_child(bullet)

func take_damage(damage_amount: int = 10):
	if invulnerable:
		return
	
	health -= damage_amount
	invulnerable = true
	invulnerability_timer = INVULNERABILITY_DURATION
	health_changed.emit(health)
	
	if health <= 0:
		_die()

func _die():
	var game_manager = get_tree().get_first_node_in_group("game_manager")
	if game_manager:
		game_manager.game_over()
	queue_free()
