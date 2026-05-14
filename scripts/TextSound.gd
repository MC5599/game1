extends AudioStreamPlayer
const sounds : Dictionary = {
	"Angry": preload("res://audio/Angry.mp3"),
	"Questioning": preload("res://audio/Questioning.mp3"),
	"Thinking": preload("res://audio/Thinking.mp3")
}
func play_sound(emote: String):
	stream = sounds[emote]
	play()
