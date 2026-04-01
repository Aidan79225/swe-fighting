extends CharacterBody2D

const SPEED = 150.0
const MAX_HEALTH = 10
const ENEMY_BULLET_SCENE = preload("res://scenes/enemy_bullet.tscn")
const SHOOT_INTERVAL_MIN = 1.0
const SHOOT_INTERVAL_MAX = 3.0
const AI_DECISION_INTERVAL = 1.0
const BOUNDARY_Y = 360
const ENEMY_MARGIN = 80
const KNOCKBACK_FORCE = 200.0
const KNOCKBACK_DECEL = 500.0

var health = MAX_HEALTH
var shoot_timer = 0.0
var next_shoot_time = 2.0
var ai_decision_timer = 0.0
var should_move_toward_player = false
var knockback_velocity = Vector2.ZERO

@onready var health_bar: ProgressBar = $HealthBar

func _ready():
	_reset_shoot_timer()
	add_to_group("enemy")
	if health_bar:
		health_bar.max_value = MAX_HEALTH
		health_bar.value = health

func _physics_process(delta: float):
	# Apply knockback deceleration
	if knockback_velocity.length() > 0:
		knockback_velocity = knockback_velocity.move_toward(Vector2.ZERO, KNOCKBACK_DECEL * delta)
		if knockback_velocity.length() < 10:
			knockback_velocity = Vector2.ZERO
	
	_ai_decision(delta)
	
	if should_move_toward_player and knockback_velocity.length() == 0:
		var player = get_tree().get_first_node_in_group("player")
		if player:
			var direction = (player.position - position).normalized()
			velocity = direction * SPEED
		else:
			velocity = Vector2.ZERO
	else:
		velocity = Vector2.ZERO
	
	# Apply knockback
	position += knockback_velocity * delta
	
	move_and_slide()
	
	_clamp_to_floor()
	
	z_index = int(position.y)
	
	var player = get_tree().get_first_node_in_group("player")
	if player:
		var player_z_height = 0
		if player.has_method("get_z_height"):
			player_z_height = player.get_z_height()
		
		# Only check collision if player is close to ground (z_height < 30)
		if player_z_height < 30:
			var distance = position.distance_to(player.position)
			if distance < 40:
				player.take_damage(25)
				queue_free()
	
	var viewport_rect = get_viewport_rect()
	if position.x < -50:
		queue_free()
	
	shoot_timer += delta
	if shoot_timer >= next_shoot_time:
		shoot()
		_reset_shoot_timer()

func _ai_decision(delta: float):
	ai_decision_timer += delta
	if ai_decision_timer >= AI_DECISION_INTERVAL:
		ai_decision_timer = 0.0
		should_move_toward_player = randf() < 0.5

func _reset_shoot_timer():
	shoot_timer = 0.0
	next_shoot_time = randf_range(SHOOT_INTERVAL_MIN, SHOOT_INTERVAL_MAX)

func shoot():
	var player = get_tree().get_first_node_in_group("player")
	if player:
		var bullet = ENEMY_BULLET_SCENE.instantiate()
		bullet.position = position
		var direction = (player.position - position).normalized()
		bullet.velocity = direction
		get_parent().add_child(bullet)

func take_damage(damage: int = 1):
	health -= damage
	if health_bar:
		health_bar.value = health
	
	# Apply knockback away from player
	var player = get_tree().get_first_node_in_group("player")
	if player:
		var knockback_dir = (position - player.position).normalized()
		knockback_velocity = knockback_dir * KNOCKBACK_FORCE
	
	if health <= 0:
		var game_manager = get_tree().get_first_node_in_group("game_manager")
		if game_manager:
			game_manager.add_score(10)
		queue_free()

func _clamp_to_floor():
	var viewport_rect = get_viewport_rect()
	var ui_height = 150
	var max_y = viewport_rect.size.y - ENEMY_MARGIN - ui_height
	position.y = clamp(position.y, BOUNDARY_Y, max_y)
