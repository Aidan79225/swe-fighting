extends CharacterBody2D



func _physics_process(delta):
	position += velocity * delta
	var viewport_rect = get_viewport_rect()
	if position.x > viewport_rect.size.x + 50:
		queue_free()
