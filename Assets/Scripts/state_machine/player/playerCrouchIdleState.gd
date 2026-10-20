extends State

## Player is crouching but not moving: "crouch" input is pressed but direction == 0


func enter(_msg: Dictionary = {}) -> void:
	character.velocity.x = 0.0
	character.animated_sprite.play("crouch_idle")
	character.ducking_hitbox.disabled = false
	character.top_obstacle_hitbox.disabled = false


func exit() -> void:
	character.ducking_hitbox.disabled = true
	character.top_obstacle_hitbox.disabled = true


func physics_update(_delta: float) -> void:
	if not character.is_on_floor():
		state_machine.transition_to("fall")
		return

	if not character.disable_standing:
		if Input.is_action_just_pressed("jump"):
			state_machine.transition_to("jump")
			return

		if Input.is_action_just_pressed("down"):
			character.set_collision_mask_value(5, false)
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
		else:
			return
	else:
		if not Input.is_action_pressed("crouch") and not character.disable_standing:
			state_machine.transition_to("walk")
			return
		else:
			state_machine.transition_to("crouchwalk")
			return
