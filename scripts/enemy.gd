extends CharacterBody2D

const SPEED = 150.0
const MAX_HEALTH = 10
const ENEMY_BULLET_SCENE = preload("res://scenes/enemy_bullet.tscn")
const SHOOT_INTERVAL_MIN = 1.0
const SHOOT_INTERVAL_MAX = 3.0

var health = MAX_HEALTH
var shoot_timer = 0.0
var next_shoot_time = 2.0

@onready var health_bar: ProgressBar = $HealthBar

func _ready():
	_reset_shoot_timer()
	add_to_group("enemy")
	if health_bar:
		health_bar.max_value = MAX_HEALTH
		health_bar.value = health

func _physics_process(delta):
	velocity = Vector2(-SPEED, 0)
	move_and_slide()
	
	z_index = int(position.y)
	
	var player = get_tree().get_first_node_in_group("player")
	if player:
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
	if health <= 0:
		var game_manager = get_tree().get_first_node_in_group("game_manager")
		if game_manager:
			game_manager.add_score(10)
		queue_free()
