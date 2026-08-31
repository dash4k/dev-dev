extends State

# Player is ledge climbing (jump input is pressed while at_ledge_top is true)
var direction := 0.0


func enter(_msg: Dictionary = {}) -> void:
	direction = -1.0 if character.animated_sprite.flip_h else 1.0
	if (direction == -1.0 and character.current_ledge.climb_type == "right") or (direction == 1.0 and character.current_ledge.climb_type == "left"):
		state_machine.transition_to("fall")
		return
	if character.on_ladder:
		character.animated_sprite.play("ledge_climb")
	else:
		character.global_position.x = character.current_ledge.global_position.x
		character.global_position.y = character.ledge_bottom_y - character.ladder_detector_top_local_offset
		character.animated_sprite.play("ledge_grab_climb")
	character.ledge_climbing_allow_ascending = true
	character.ledge_climbing = true
	character.velocity.x = 0
	character.velocity.y = 0
	character.ducking_hitbox.disabled = false


func exit() -> void:
	character.ducking_hitbox.disabled = true


func physics_update(_delta: float) -> void:
	character.velocity.x = 0
	character.velocity.y = 0
	if character.ledge_climbing:
		if character.animated_sprite.animation == "ledge_grab_climb":
			match character.animated_sprite.frame:
				0:
					return
				4:
					character.global_position.x += (2 * direction)
		elif character.animated_sprite.animation == "ledge_climb":
			match character.animated_sprite.frame:
				3:
					character.global_position.x += (2 * direction)
		if character.ledge_climbing_allow_ascending:
			if character.on_ladder:
				character.global_position.y -= 0.7
			else:
				character.global_position.y -= 0.8
	else:
		state_machine.transition_to("land")
		return
