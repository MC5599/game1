extends Node2D
@onready var character_sprite = $CanvasLayer2/Control/CharacterSprite
@onready var dialog_ui = $CanvasLayer2/DialogueUI
@onready var background = $CanvasLayer/TextureRect
var transition_effect: String = "fade"
var dialog_file: String = "res://resources/story/intro_scene.json"
var dialog_index: int = 0
var dialog_lines : Array = []
var question_no : int = 0
func _ready():
	dialog_lines = load_dialog(dialog_file)
	dialog_ui.text_animation_done.connect(_on_text_animation_done)
	dialog_ui.choice_selected.connect(_on_choice_selected)
	SceneManager.transition_out_completed.connect(_on_transition_out_completed)
	SceneManager.transition_in_completed.connect(_on_transition_in_completed)
	dialog_index = 0
	SceneManager.transition_in()
func _input(event):
	var line = dialog_lines[dialog_index]
	var has_choices = line.has("choices")
	if event.is_action_pressed("next_line") and not has_choices:
		if dialog_ui.animate_text:
			dialog_ui.skip_text_animation()
		else:
			if dialog_index < len(dialog_lines) - 1:
				dialog_index += 1
				process_current_line()
func process_current_line():
	if dialog_index >= dialog_lines.size() or dialog_index < 0:
		printerr("Error: dialog_index out of bounds: ", dialog_index)
	var line = dialog_lines[dialog_index]
	if line.has("next_scene"):
		var next_scene = line["next_scene"]
		dialog_file = "res://resources/story/" + next_scene + ".json" if !next_scene.is_empty() else ""
		transition_effect = line.get("transition", "fade")
		SceneManager.transition_out(transition_effect)
		return
	if line.has("location"):
		background.texture = load("res://sprites/images/" + line["location"] + ".png")
		dialog_index += 1
		process_current_line()
	if line.has("random"):
		question_no = randi_range(1, 100)
		if line["random"] == "30":
			if question_no <= 30:
				dialog_index += 1
			else:
				dialog_index += 2
		if line["random"] == "50":
			if question_no <= 50:
				dialog_index += 1
			else:
				dialog_index += 2
	if line.has("go_to"):
		dialog_index = get_anchor_position(line["go_to"])
		process_current_line()
		return
	if line.has("anchor"):
		dialog_index += 1
		process_current_line()
		return
	if line.has("show_character"):
		var character_name = characterInfo.get_enum_from_string(line["show_character"])
		character_sprite.change_character(character_name, line.get("expression", ""))
	elif line.has("speaker"):
		var character_name = characterInfo.get_enum_from_string(line["speaker"])
		character_sprite.change_character(character_name, line.get("expression", ""))
	if line.has("choices"):
		dialog_ui.display_choices(line["choices"])
	elif line.has("emotion"):
		var speaker_name = characterInfo.get_enum_from_string(line["speaker"])
		dialog_ui.change_line(speaker_name, line["emotion"], line["text"])
	elif line.has("text"):
		var speaker_name = characterInfo.get_enum_from_string(line["speaker"])
		dialog_ui.change_line(speaker_name, "", line["text"])
	else:
		dialog_index += 1
		return
func get_anchor_position(anchor: String):
	for i in range(dialog_lines.size()):
		if dialog_lines[i].has("anchor") and dialog_lines[i]["anchor"] == anchor:
			return i
	printerr("Error: Could not find anchor '", anchor, "'")
	return null
func load_dialog(file_path):
	if not FileAccess.file_exists(file_path):
		printerr("File does not exist: ", file_path)
		return null
	var file = FileAccess.open(file_path, FileAccess.READ)
	if file == null:
		printerr("Failed to open file: ", file_path)
		return null
	var content = file.get_as_text()
	var json_content = JSON.parse_string(content)
	if json_content == null:
		printerr("Failed to parse JSON file: ", file_path)
		return null
	return json_content
func _on_text_animation_done():
	character_sprite.play_idle_animation()
func _on_choice_selected(anchor : String):
	dialog_index = get_anchor_position(anchor)
	process_current_line()
func _on_transition_out_completed():
	if !dialog_file.is_empty():
		dialog_lines = load_dialog(dialog_file)
		dialog_index = 0
		var first_line = dialog_lines[dialog_index]
		if first_line.has("location"):
			background.texture = load("res://sprites/images/" + first_line["location"] + ".png")
			dialog_index += 1
		SceneManager.transition_in(transition_effect)
	else:
		print("End")
func _on_transition_in_completed():
	process_current_line()
