extends Node2D
@onready var start_button = $CanvasLayer2/CenterContainer/VBoxContainer/VBoxContainer/Button
@onready var exit_button = $CanvasLayer2/CenterContainer/VBoxContainer/VBoxContainer/Button2
func _ready():
	start_button.pressed.connect(_on_start_button_pressed)
	exit_button.pressed.connect(_on_exit_button_pressed)
	SceneManager.transition_out_completed.connect(_on_transition_out_completed, CONNECT_ONE_SHOT)
func _on_start_button_pressed():
	SceneManager.transition_out()
func _on_transition_out_completed():
	SceneManager.change_scene("res://scenes/main_scene.tscn")
func _on_exit_button_pressed():
	get_tree().quit()
