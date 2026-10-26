extends State

## Player standing still: no inputs (doing absolutely nothing)


func enter(_msg: Dictionary = {}) -> void:
	character.velocity = Vector2.ZERO
	character.animated_sprite.play("idle")
	character.standing_hitbox.disabled = false


func exit() -> void:
	character.standing_hitbox.disabled = true


func physics_update(_delta: float) -> void:
	if not character.is_on_floor():
		character.start_coyote_time()
		state_machine.transition_to("fall")
		return

	if Input.is_action_just_pressed("jump"):
		if character.on_ladder:
			state_machine.transition_to("climb")
			return
		state_machine.transition_to("jump", {"speed_multiplier": 1.0})
		return

	if Input.is_action_just_pressed("down"):
		if character.on_ladder:
			state_machine.transition_to("climb")
			return

	if Input.is_action_just_pressed("attack_1"):
		state_machine.transition_to("attack1")
		return
	if Input.is_action_pressed("attack_2"):
		state_machine.transition_to("attack2")
		return
	if Input.is_action_just_pressed("shoot"):
		state_machine.transition_to("pistolshoot")
		return

	if Input.is_action_pressed("crouch"):
		state_machine.transition_to("crouchidle")
		return

	if character.interacting and Input.is_action_just_pressed("interact"):
		if character.current_box:
			state_machine.transition_to("objectgrabidle")
		elif character.current_flower:
			state_machine.transition_to("flowergrab")
		return

	var direction := Input.get_axis("move_left", "move_right")
	if direction != 0:
		if (((direction < 0 and character.moving_left) and not Input.is_action_pressed("move_right")) or ((direction > 0 and character.moving_right)  and not Input.is_action_pressed("move_left"))) and not character.roll_on_cooldown:
			state_machine.transition_to("roll", {"direction": direction})
			return

		if Input.is_action_pressed("crouch"):
			state_machine.transition_to("crouchwalk")
		elif Input.is_action_pressed("run"):
			state_machine.transition_to("run", {"direction": direction})
		else:
			state_machine.transition_to("walk", {"direction": direction})
		return
