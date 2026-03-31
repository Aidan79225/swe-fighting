extends CanvasLayer
class_name GameOverScreen

@onready var final_score_label = $FinalScoreLabel
@onready var floor_reached_label = $FloorReachedLabel

func show_game_over(score: int, floor: int):
	visible = true
	final_score_label.text = "Final Score: %d" % score
	floor_reached_label.text = "Reached Floor %d" % floor

func _on_restart_pressed():
	get_tree().reload_current_scene()

func _on_quit_pressed():
	get_tree().quit()