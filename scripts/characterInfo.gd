class_name characterInfo
extends Node
enum Name {
	DETECTIVE1,
	YOU
}
const CHARACTER_DETAILS : Dictionary = {
	Name.DETECTIVE1: {
		"name": "Detective Hearts",
		"sprite_frames": preload("res://resources/detective1_sprites.tres")
	},
	Name.YOU: {
		"name": "You",
		"sprite_frames": null
	}
}
static func get_enum_from_string(string_value: String) -> int:
	var upper_string = string_value.to_upper()
	if Name.has(upper_string):
		return Name[upper_string]
	else:
		push_error("Invalid Character Name: " + string_value)
		return -1
