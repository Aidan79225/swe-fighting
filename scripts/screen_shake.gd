extends Camera2D

var shake_amount: float = 0.0
var shake_duration: float = 0.0
var original_offset: Vector2

func _ready():
	original_offset = offset

func _process(delta):
	if shake_duration > 0:
		shake_duration -= delta
		var shake = Vector2(
			randf_range(-shake_amount, shake_amount),
			randf_range(-shake_amount, shake_amount)
		)
		offset = original_offset + shake
	else:
		offset = original_offset

func start_shake(amount: float, duration: float):
	shake_amount = amount
	shake_duration = duration
