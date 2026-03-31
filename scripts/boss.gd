extends Enemy
class_name Boss

@export var max_phases: int = 3
@export var phase_health_multiplier: float = 0.7

var current_phase: int = 1
var phase_timer: float = 0.0
var attack_pattern: int = 0

func _ready():
	super._ready()
	health *= current_phase

func _physics_process(delta):
	super._physics_process(delta)
	phase_timer += delta
	
	if health <= 0:
		if current_phase < max_phases:
			start_next_phase()
		else:
			defeat()
	
	match current_phase:
		1: phase_1_behavior(delta)
		2: phase_2_behavior(delta)
		3: phase_3_behavior(delta)

func start_next_phase():
	current_phase += 1
	health = int(health * (1.0 / phase_health_multiplier)) + 1
	phase_timer = 0.0
	attack_pattern = (attack_pattern + 1) % 3
	on_phase_start()

func on_phase_start():
	play_phase_transition_effect()

func play_phase_transition_effect():
	modulate = Color.RED
	var tween = create_tween()
	tween.tween_property(self, "modulate", Color.WHITE, 0.5)

func defeat():
	died.emit(points * 10, [DropType.WEAPON, DropType.ARTIFACT])
	queue_free()

func phase_1_behavior(delta):
	position.x += sin(time_elapsed * 2) * 2

func phase_2_behavior(delta):
	position.x += sin(time_elapsed * 3) * 3

func phase_3_behavior(delta):
	position.x += sin(time_elapsed * 4) * 4

func get_projectile_pool():
	var pool = get_tree().get_first_node_in_group("projectile_pool")
	if not pool:
		pool = get_tree().root.get_node("ProjectilePool")
	return pool

func fire_burst(count: int):
	var pool = get_projectile_pool()
	if not pool:
		return
	
	for i in range(count):
		var proj = pool.get_enemy_projectile()
		proj.position = position
		proj.direction = Vector2.DOWN
		proj.speed = 200.0
		proj.damage = 1

func fire_spread(count: int):
	var pool = get_projectile_pool()
	if not pool:
		return
	
	var start_angle = -30.0
	var end_angle = 30.0
	var angle_step = 0.0
	if count > 1:
		angle_step = (end_angle - start_angle) / (count - 1)
	
	for i in range(count):
		var angle = deg_to_rad(start_angle + i * angle_step)
		var dir = Vector2.DOWN.rotated(angle)
		var proj = pool.get_enemy_projectile()
		proj.position = position
		proj.direction = dir
		proj.speed = 180.0
		proj.damage = 1

func spawn_chasers(count: int):
	var pool = get_projectile_pool()
	if not pool:
		return
	
	for i in range(count):
		var proj = pool.get_enemy_projectile()
		proj.position = position + Vector2(randf_range(-20, 20), randf_range(-10, 10))
		proj.direction = Vector2.DOWN
		proj.speed = 150.0
		proj.damage = 1
		proj.homing = true

func fire_missiles(count: int):
	var pool = get_projectile_pool()
	if not pool:
		return
	
	for i in range(count):
		var proj = pool.get_enemy_projectile()
		proj.position = position + Vector2(randf_range(-30, 30), 0)
		proj.direction = Vector2.DOWN
		proj.speed = 120.0
		proj.damage = 2
		proj.explosive = true
