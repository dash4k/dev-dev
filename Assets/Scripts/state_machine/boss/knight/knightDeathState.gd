extends State


func enter(_msg: Dictionary = {}) -> void:
	character.animated_sprite.play("death")
	await character.animated_sprite.animation_finished
	character.queue_free()
