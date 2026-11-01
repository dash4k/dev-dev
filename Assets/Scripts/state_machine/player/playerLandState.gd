extends State

## Player is landing: velocity.y reaches 500 or more


func enter(_msg: Dictionary = {}) -> void:
	character.animated_sprite.play("land")
	character.velocity.x = 0
	character.velocity.y = 0
	character.ducking_hitbox.disabled = false
	character.top_obstacle_hitbox.disabled = false
	Utils.play_sfx(character, "LANDING", 1, 1.3)


func exit() -> void:
	character.ducking_hitbox.disabled = true
	character.top_obstacle_hitbox.disabled = false


func physics_update(_delta: float) -> void:
	if character.landing:
		return
	else:
		if character.disable_standing:
			state_machine.transition_to("crouchidle")
			return
		state_machine.transition_to("idle")
		return
