extends CharacterBody2D

const BULLET_SPEED = 400.0
const BOUNDARY_Y = 360
const BULLET_MARGIN = 80

func _ready():
	add_to_group("enemy_bullet")

func _physics_process(delta):
	var movement = velocity * BULLET_SPEED * delta
	position += movement
	
	_clamp_to_floor()
	
	var player = get_tree().get_first_node_in_group("player")
	if player:
		var player_z_height = 0
		if player.has_method("get_z_height"):
			player_z_height = player.get_z_height()
		
		# Only hit if player is close to ground (z_height < 30)
		if player_z_height < 30:
			var distance = position.distance_to(player.position)
			if distance < 20:
				player.take_damage(10)
				queue_free()
				return
	
	var viewport_rect = get_viewport_rect()
	if position.x < -50 or position.y < -50 or position.y > viewport_rect.size.y + 50:
		queue_free()

func _clamp_to_floor():
	var viewport_rect = get_viewport_rect()
	var ui_height = 150
	var max_y = viewport_rect.size.y - BULLET_MARGIN - ui_height
	position.y = clamp(position.y, BOUNDARY_Y, max_y)
