extends CharacterBody2D

signal health_changed(new_health)

const SPEED = 400.0
const DASH_SPEED_MULTIPLIER = 2.5
const DASH_DURATION = 0.2
const DASH_COOLDOWN = 2.0

const SWING_DAMAGE = 5
const SWING_RANGE = 200.0
const SWING_ANGLE = 90.0

const JUMP_UP_DURATION = 0.3
const JUMP_PEAK_DURATION = 0.1
const JUMP_DOWN_DURATION = 0.3
const JUMP_HEIGHT = 150.0
const BOUNDARY_Y = 360  # Half of screen (720/2)

const JUMP_COOLDOWN = 0.5
const SWING_COOLDOWN = 0.3

const SWING_TEXTURES_LEFT = [
	preload("res://textures/character/swing_left_0.png"),
	preload("res://textures/character/swing_left_1.png"),
	preload("res://textures/character/swing_left_2.png"),
	preload("res://textures/character/swing_left_3.png"),
]

const SWING_TEXTURES_RIGHT = [
	preload("res://textures/character/swing_right_0.png"),
	preload("res://textures/character/swing_right_1.png"),
	preload("res://textures/character/swing_right_2.png"),
	preload("res://textures/character/swing_right_3.png"),
]

var shoot_direction = Vector2(1, 0)
var is_dashing = false
var dash_cooldown_timer = 0.0
var dash_direction = Vector2.RIGHT
var swing_cooldown_timer = 0.0

const MAX_HEALTH = 100
var health = MAX_HEALTH
var invulnerable = false
const INVULNERABILITY_DURATION = 1.5
var invulnerability_timer = 0.0

var is_swinging = false
var swing_direction = Vector2.RIGHT

var is_jumping = false
var jump_cooldown_timer = 0.0
var base_scale = Vector2(1, 1)
var jump_scale = Vector2(1.3, 1.3)
var z_height = 0  # Z軸高度 (0 = 地面)

var jump_timer = 0.0
var jump_phase = 0  # 0=ground, 1=up, 2=peak, 3=down

var swing_pressed = false
var swing_frame = 0

@onready var sprite_right = $SpriteRight
@onready var sprite_left = $SpriteLeft
@onready var shadow = $Shadow

func _ready():
	position = Vector2(200, 300)
	dash_cooldown_timer = 0.0
	jump_cooldown_timer = 0.0
	swing_cooldown_timer = 0.0
	add_to_group("player")
	if sprite_right:
		base_scale = sprite_right.scale
	_update_sprite()

func _update_sprite():
	if sprite_right and sprite_left:
		var facing_left = swing_direction.x < 0
		sprite_right.visible = not facing_left
		sprite_left.visible = facing_left

func _physics_process(delta):
	if is_dashing:
		_process_dash(delta)
	else:
		velocity = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down") * SPEED
		
		if is_jumping:
			velocity.y = 0
		
		position += velocity * delta
	
	_process_cooldown(delta)
	_process_jump_cooldown(delta)
	_process_jump_movement(delta)
	_update_z_index()
	
	if swing_pressed and not is_swinging and swing_cooldown_timer <= 0:
		perform_swing()
		swing_pressed = false
	
	if is_swinging:
		_update_swing_sprite()
	
	if is_jumping:
		_clamp_to_screen(true)
	else:
		_clamp_to_screen(false)
	
	if invulnerable:
		invulnerability_timer -= delta
		if invulnerability_timer <= 0:
			invulnerable = false

func _process_dash(delta):
	var direction = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if direction != Vector2.ZERO:
		dash_direction = direction
	position += dash_direction.normalized() * SPEED * DASH_SPEED_MULTIPLIER * delta
	if is_jumping:
		_process_jump_movement(delta)
	_clamp_to_screen()

func _process_cooldown(delta):
	if dash_cooldown_timer > 0:
		dash_cooldown_timer -= delta
	if swing_cooldown_timer > 0:
		swing_cooldown_timer -= delta

func _process_jump_cooldown(delta):
	if jump_cooldown_timer > 0:
		jump_cooldown_timer -= delta

func _clamp_to_screen(allow_boundary_cross: bool = false):
	var viewport_rect = get_viewport_rect()
	var margin = 50
	var ui_height = 150
	var min_y = margin
	var max_y = viewport_rect.size.y - margin - ui_height
	
	if allow_boundary_cross:
		position.y = clamp(position.y, min_y, max_y)
	else:
		position.y = clamp(position.y, BOUNDARY_Y, max_y)
	
	_clamp_to_screen_x()

func _clamp_to_screen_x():
	var viewport_rect = get_viewport_rect()
	var margin = 50
	position.x = clamp(position.x, margin, viewport_rect.size.x - margin)

func _process_jump_movement(delta):
	if not is_jumping:
		return
	
	jump_timer += delta
	var movement_this_frame = 0.0
	
	if jump_phase == 1:  # going up
		if jump_timer >= JUMP_UP_DURATION:
			jump_timer = 0
			jump_phase = 2
		z_height = JUMP_HEIGHT * (jump_timer / JUMP_UP_DURATION)
		movement_this_frame = JUMP_HEIGHT * delta / JUMP_UP_DURATION
		position.y -= movement_this_frame
	elif jump_phase == 2:  # peak
		if jump_timer >= JUMP_PEAK_DURATION:
			jump_timer = 0
			jump_phase = 3
		z_height = JUMP_HEIGHT
	elif jump_phase == 3:  # going down
		if jump_timer >= JUMP_DOWN_DURATION:
			is_jumping = false
			z_height = 0
			jump_phase = 0
			jump_timer = 0
			# Reset to ground level (below boundary)
			if position.y < BOUNDARY_Y:
				position.y = BOUNDARY_Y
		else:
			z_height = JUMP_HEIGHT * (1.0 - (jump_timer / JUMP_DOWN_DURATION))
			movement_this_frame = JUMP_HEIGHT * delta / JUMP_DOWN_DURATION
			position.y += movement_this_frame
	
	# Only clamp X during jump, allow Y movement
	_clamp_to_screen_x()
	
	_update_z_index()

func _update_z_index():
	z_index = int(position.y) + int(z_height)
	
	if sprite_right:
		var height_scale = 1.0 + (z_height / JUMP_HEIGHT) * 0.3
		sprite_right.scale = base_scale * height_scale
	if sprite_left:
		var height_scale = 1.0 + (z_height / JUMP_HEIGHT) * 0.3
		sprite_left.scale = base_scale * height_scale
	
	if shadow:
		shadow.modulate.a = 0.3 - (z_height / JUMP_HEIGHT) * 0.2

func _unhandled_input(event):
	if event.is_action_pressed("shoot") or event.is_action_pressed("ui_accept"):
		swing_pressed = true
	
	if event.is_action_pressed("dash") and not is_dashing and dash_cooldown_timer <= 0:
		_start_dash()
	
	if event.is_action_pressed("jump") and not is_jumping and jump_cooldown_timer <= 0:
		_do_jump()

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

func _do_jump():
	is_jumping = true
	jump_cooldown_timer = JUMP_COOLDOWN
	jump_timer = 0
	jump_phase = 1
	z_height = 0

func perform_swing():
	is_swinging = true
	swing_cooldown_timer = SWING_COOLDOWN
	swing_frame = 0
	
	# Use current input direction, or fall back to dash_direction
	var input_dir = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	swing_direction = input_dir
	if swing_direction == Vector2.ZERO:
		swing_direction = dash_direction
	
	_update_sprite()
	
	# Run swing animation (4 frames)
	for i in range(4):
		swing_frame = i
		_update_swing_sprite()
		_perform_swing_hit()
		await get_tree().create_timer(0.04).timeout
	
	is_swinging = false
	_update_sprite()

func _perform_swing_hit():
	var hit_enemies = []
	var enemies = get_tree().get_nodes_in_group("enemy")
	for enemy in enemies:
		var to_enemy = enemy.position - position
		var distance = to_enemy.length()
		
		if distance > SWING_RANGE:
			continue
		
		var angle_to_enemy = swing_direction.normalized().angle_to(to_enemy.normalized())
		var half_angle = deg_to_rad(SWING_ANGLE / 2.0)
		
		if abs(angle_to_enemy) <= half_angle:
			enemy.take_damage(SWING_DAMAGE)
			hit_enemies.append(enemy)
	
	# Also destroy enemy bullets in range
	var bullets = get_tree().get_nodes_in_group("enemy_bullet")
	for bullet in bullets:
		var to_bullet = bullet.position - position
		var distance = to_bullet.length()
		
		if distance > SWING_RANGE:
			continue
		
		var angle_to_bullet = swing_direction.normalized().angle_to(to_bullet.normalized())
		var half_angle = deg_to_rad(SWING_ANGLE / 2.0)
		
		if abs(angle_to_bullet) <= half_angle:
			bullet.queue_free()
	
	if hit_enemies.size() > 0:
		_hitstop()
		_screen_shake()

func _update_swing_sprite():
	var facing_left = swing_direction.x < 0
	var sprite = sprite_left if facing_left else sprite_right
	if sprite:
		var textures = SWING_TEXTURES_LEFT if facing_left else SWING_TEXTURES_RIGHT
		sprite.texture = textures[swing_frame]

func _hitstop():
	for i in range(15):
		await get_tree().physics_frame

func _screen_shake():
	var main = get_tree().root.get_node("Main")
	if main:
		var original_pos = main.position
		for i in range(8):
			var offset = Vector2(randf_range(-5, 5), randf_range(-5, 5))
			main.position = original_pos + offset
			await get_tree().create_timer(0.02).timeout
		main.position = original_pos

func take_damage(damage_amount: int = 10):
	if invulnerable:
		return
	
	health -= damage_amount
	invulnerable = true
	invulnerability_timer = INVULNERABILITY_DURATION
	health_changed.emit(health)
	_hitstop()
	_screen_shake()
	
	if health <= 0:
		_die()

func _die():
	var game_manager = get_tree().get_first_node_in_group("game_manager")
	if game_manager:
		game_manager.game_over()
	queue_free()

func get_z_height():
	return z_height
