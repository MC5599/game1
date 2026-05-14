extends Control
signal text_animation_done
signal choice_selected
const ChoiceButtonScene = preload("res://scenes/button.tscn")
@onready var dialog_line = $VBoxContainer/DialogueBox/MarginContainer/DialogLine
@onready var speaker_name = $VBoxContainer/NameBox/MarginContainer/SpeakerName
@onready var text_sound = $TextSound
@onready var choice_list = $VBoxContainer/ChoiceContainer/ChoiceList
const ANIMATION_SPEED : int = 30
var animate_text : bool = false
var current_visible_words : int = 0
var current_character_details : Dictionary
var choice_record : String
func _ready():
	choice_list.hide()
	dialog_line.text = ""
	speaker_name.text = ""
func _process(delta):
	if animate_text:
		if dialog_line.visible_ratio < 1:
			dialog_line.visible_ratio += (1.0/dialog_line.text.length()) * (ANIMATION_SPEED * delta)
			if dialog_line.visible_characters > current_visible_words:
				current_visible_words = dialog_line.visible_characters
		else:
			animate_text = false
			text_animation_done.emit()
func change_line(character_name: characterInfo.Name, emotion: String, line: String):
	current_character_details = characterInfo.CHARACTER_DETAILS[character_name]
	speaker_name.text = current_character_details["name"]
	current_visible_words = 0
	dialog_line.text = line
	dialog_line.visible_characters = 0
	animate_text = true
	if not emotion == "":
		text_sound.play_sound(emotion)
func skip_text_animation():
	dialog_line.visible_ratio = 1
func display_choices(choices : Array):
	for child in choice_list.get_children():
		child.queue_free()
	for choice in choices:
		var choice_button = ChoiceButtonScene.instantiate()
		choice_button.text = choice["text"]
		choice_button.pressed.connect(_on_choice_button_pressed.bind(choice["go_to"]))
		choice_list.add_child(choice_button)
	choice_list.show()
func _on_choice_button_pressed(anchor : String):
	choice_selected.emit(anchor)
	choice_list.hide()
	choice_record = choice_record + anchor
	print(choice_record)
