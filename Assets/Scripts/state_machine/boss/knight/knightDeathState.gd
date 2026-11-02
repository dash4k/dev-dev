extends State


func enter(_msg: Dictionary = {}) -> void:
	character.animated_sprite.play("death")
	Utils.play_sfx(character, "DEATH", 0.9, 1.1, "SFX_BOSS", "boss")
	await character.animated_sprite.animation_finished
	character.queue_free()
