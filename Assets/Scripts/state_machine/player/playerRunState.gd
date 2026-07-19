extends State

## Player is running: "run" input is pressed
var initial_direction := 0.0


func enter(_msg: Dictionary = {}) -> void:
	character.animated_sprite.play("run")
	initial_direction = _msg.get("direction", 0.0)
	if not character.roll_on_cooldown:
		character.setup_rolling(initial_direction)


func physics_update(_delta: float) -> void:
	if not character.is_on_floor():
		state_machine.transition_to("fall")
		return

	if Input.is_action_just_pressed("jump"):
		state_machine.transition_to("jump", {"speed_multiplier": character.RUNNING_SPEED_MULTIPLIER})
		return

	if Input.is_action_just_pressed("crouch"):
		state_machine.transition_to("crouch")
		return

	if Input.is_action_just_pressed("attack_1"):
		state_machine.transition_to("attack1")
		return
	if Input.is_action_just_pressed("attack_2"):
		state_machine.transition_to("attack2")
		return

	var direction := Input.get_axis("move_left", "move_right")
	character.change_direction(direction)

	if direction == 0:
		if Input.is_action_just_pressed("crouch"):
			state_machine.transition_to("crouchidle")
			return
		state_machine.transition_to("idle")
		return

	if not Input.is_action_pressed("run"):
		state_machine.transition_to("walk")
		return

	if Input.is_action_pressed("crouch"):
		state_machine.transition_to("crouchwalk")
		return

	character.velocity.x = direction * character.SPEED * character.RUNNING_SPEED_MULTIPLIER
