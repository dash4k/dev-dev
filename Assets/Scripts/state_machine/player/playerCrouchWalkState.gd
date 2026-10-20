extends State

## Player is crouch walking: "move_left" or "move_right" input is pressed while "crouch" is being pressed at the same time


func enter(_msg: Dictionary = {}) -> void:
	character.animated_sprite.play("crouch_walk")
	character.ducking_hitbox.disabled = false
	character.top_obstacle_hitbox.disabled = false


func exit() -> void:
	character.ducking_hitbox.disabled = true
	character.top_obstacle_hitbox.disabled = true


func physics_update(_delta: float) -> void:
	if not character.is_on_floor():
		character.start_coyote_time()
		state_machine.transition_to("fall")
		return

	if not character.disable_standing:
		if Input.is_action_just_pressed("jump"):
			state_machine.transition_to("jump", {"speed_multiplier": character.CROUCHING_SPEED_MULTIPLIER})
			return

		if Input.is_action_just_pressed("attack_1"):
			state_machine.transition_to("attack1")
			return
		if Input.is_action_just_pressed("attack_2"):
			state_machine.transition_to("attack2")
			return
		if Input.is_action_just_pressed("shoot"):
			state_machine.transition_to("pistolshoot")
			return

	var direction := Input.get_axis("move_left", "move_right")
	character.change_direction(direction)

	if direction == 0:
		if not Input.is_action_pressed("crouch") and not character.disable_standing:
			state_machine.transition_to("idle")
			return
		state_machine.transition_to("crouchidle")
		return

	if not Input.is_action_pressed("crouch") and not character.disable_standing:
		state_machine.transition_to("walk")
		return

	character.velocity.x = direction * character.SPEED * character.CROUCHING_SPEED_MULTIPLIER
