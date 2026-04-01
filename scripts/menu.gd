extends Control

func _ready():
	$RightPanel/MenuOptions/StartButton.pressed.connect(_on_start_pressed)
	$RightPanel/MenuOptions/WeaponButton.pressed.connect(_on_weapon_pressed)
	$RightPanel/MenuOptions/ExitButton.pressed.connect(_on_exit_pressed)

func _on_start_pressed():
	get_tree().change_scene_to_file("res://scenes/main.tscn")

func _on_weapon_pressed():
	print("Weapon setup - coming soon!")

func _on_exit_pressed():
	get_tree().quit()
