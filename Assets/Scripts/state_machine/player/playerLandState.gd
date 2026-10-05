extends State

## Player is landing: velocity.y reaches 500 or more


func enter(_msg: Dictionary = {}) -> void:
	character.animated_sprite.play("land")
	character.velocity.x = 0
	character.velocity.y = 0
	character.ducking_hitbox.disabled = false
	character.play_sfx("LANDING", 1, 1.3)


func exit() -> void:
	character.ducking_hitbox.disabled = true


func physics_update(_delta: float) -> void:
	if character.landing:
		return
	else:
		state_machine.transition_to("idle")
		return
