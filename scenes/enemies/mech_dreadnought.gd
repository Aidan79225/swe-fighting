extends Boss
class_name MechDreadnought

func phase_1_behavior(delta):
	if phase_timer > 2.0:
		fire_burst(3)
		phase_timer = 0

func phase_2_behavior(delta):
	if phase_timer > 1.5:
		fire_spread(5)
		spawn_chasers(2)
		phase_timer = 0

func phase_3_behavior(delta):
	if phase_timer > 1.0:
		fire_spread(8)
		spawn_chasers(4)
		fire_missiles(3)
		phase_timer = 0
