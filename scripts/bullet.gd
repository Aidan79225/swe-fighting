extends CharacterBody2D


func _physics_process(delta):
	position += velocity * delta
	
	var enemies = get_tree().get_nodes_in_group("enemy")
	for enemy in enemies:
		if position.distance_to(enemy.position) < 30:
			enemy.take_damage(1)
			queue_free()
			return
	
	var viewport_rect = get_viewport_rect()
	if position.x > viewport_rect.size.x + 50:
		queue_free()
