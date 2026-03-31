extends CharacterBody2D

#var velocity = Vector2(1, 0)

func _physics_process(delta):
	position += velocity * delta
	
	var enemies = get_tree().get_nodes_in_group("enemy")
	for enemy in enemies:
		if position.distance_to(enemy.position) < 30:
			enemy.queue_free()
			var game_manager = get_tree().get_first_node_in_group("game_manager")
			if game_manager:
				game_manager.add_score(10)
			queue_free()
			return
	
	var viewport_rect = get_viewport_rect()
	if position.x > viewport_rect.size.x + 50:
		queue_free()
