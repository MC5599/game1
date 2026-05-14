extends Node2D
@onready var animated_sprite = $AnimatedSprite
func _ready():
	self.modulate.a = 0
func change_character(character_name : characterInfo.Name, expression : String):
	var sprite_frames = characterInfo.CHARACTER_DETAILS[character_name]["sprite_frames"]
	var stance = "Idle"
	var animation_name = expression
	if sprite_frames:
		animated_sprite.sprite_frames = sprite_frames
		if animated_sprite.sprite_frames.has_animation(animation_name):
			animated_sprite.play(animation_name)
		else:
			animated_sprite.play(stance)
	else:
		play_idle_animation()
	if self.modulate.a == 0:
		create_tween().tween_property(self, "modulate:a", 1.0, 0.3)
func play_idle_animation():
	var last_animation = animated_sprite.animation
	if last_animation and not last_animation.ends_with("Idle"):
		var idle_animation = last_animation + "-Idle"
		if animated_sprite.sprite_frames.has_animation(idle_animation):
			animated_sprite.play(idle_animation)
		else:
			animated_sprite.play("Idle")
