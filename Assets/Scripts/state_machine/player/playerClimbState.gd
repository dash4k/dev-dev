extends State

## Player is climbing a wall: on_ladder is true and "jump" input is pressed

func enter(_msg: Dictionary = {}) -> void:
	if not character.current_ladder:
		state_machine.transition_to("idle")
		return

	character.global_position.x = character.current_ladder.global_position.x

	if character.at_ledge_top:
		character.global_position.y = character.ledge_bottom_y - character.ladder_detector_top_local_offset

	if character.current_ladder.climb_type == "back":
		character.animated_sprite.play("climb_back")
	else:
		character.animated_sprite.play("climb_side")
		if character.current_ladder.climb_type == "left":
			character.change_direction(-1.0)
		else:
			character.change_direction(1.0)

	character.velocity.x = 0.0
	character.velocity.y = 0.0
	
	character.standing_hitbox.disabled = false


func exit() -> void:
	character.standing_hitbox.disabled = true


func physics_update(_delta: float) -> void:
	if character.is_on_floor() and Input.is_action_pressed("down"):
		state_machine.transition_to("idle")
		return

	if not character.on_ladder:
		state_machine.transition_to("fall")
		return
	
	if character.at_ladder_top:
		if (
			(character.current_ladder.climb_type == "back" and (Input.is_action_just_pressed("move_left")
			or Input.is_action_just_pressed("move_right"))) or (character.current_ladder.climb_type == "left"
			and Input.is_action_just_pressed("move_right")) or (character.current_ladder.climb_type == "right"
			and Input.is_action_just_pressed("move_left"))
		):
				state_machine.transition_to("fall")
				return

		if character.current_ladder.climb_type == "back" and Input.is_action_just_pressed("jump"):
			state_machine.transition_to("jump", {"speed_multiplier": 1.0})
			return
	if character.at_ledge_top:
		if Input.is_action_just_pressed("jump"):
			state_machine.transition_to("ledgeclimb")
			return
		elif (
			(character.current_ladder.climb_type == "left"
			and Input.is_action_just_pressed("move_right"))
			or (character.current_ladder.climb_type == "right"
			and Input.is_action_just_pressed("move_left"))
		):
			state_machine.transition_to("fall")
			return

	var direction := Input.get_axis("jump", "down")
	if direction:
		character.velocity.y = direction * character.SPEED
		if (character.at_ladder_top or character.at_ledge_top) and character.velocity.y < 0:
			character.velocity.y = 0
			character.animated_sprite.pause()
			return
		character.velocity.x = 0
		if character.current_ladder.climb_type == "back":
			character.animated_sprite.play("climb_back")
		else:
			character.animated_sprite.play("climb_side")
			if character.current_ladder.climb_type == "left":
				character.change_direction(-1.0)
	else:
		character.animated_sprite.pause()
		character.velocity.y = 0
		character.velocity.x = 0
