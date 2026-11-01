extends State


func enter(_msg: Dictionary = {}) -> void:
	character.animated_sprite.play("flower_grab")
	character.grabbing = true
	character.ducking_hitbox.disabled = false
	character.velocity.x = 0.0
	character.velocity.y = 0.0


func exit() -> void:
	character.ducking_hitbox.disabled = true


func physics_update(_delta: float) -> void:
	if character.grabbing:
		match character.animated_sprite.frame:
			9:
				if character.current_flower:
					character.current_flower.grabbed()
					Utils.play_sfx(character, "FLOWER_PICKUP", 1.0, 1.0)
			_:
				return
	else:
		state_machine.transition_to("idle")
