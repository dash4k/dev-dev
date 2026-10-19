extends State

## Player rolling state: "move_left" or "move_right" input is pressed twice in a short duration
var initial_direction := 0.0


func enter(_msg: Dictionary = {}) -> void:
	initial_direction = _msg.get("direction", 0.0)
	character.animated_sprite.play("roll")
	character.velocity.x = initial_direction * character.SPEED * character.ROLLING_SPEED_MULTIPLIER
	character.trigger_rolling()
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

	if character.rolling:
		character.velocity.x = move_toward(character.velocity.x, 0, character.ROLLING_SPEED_MULTIPLIER * _delta)
	else:
		var direction := Input.get_axis("move_left", "move_right")

		if direction == 0 :
			if character.disable_standing:
				state_machine.transition_to("crouchidle")
				return
			state_machine.transition_to("idle")
			return

		if character.disable_standing:
			state_machine.transition_to("crouchwalk")
			return
		if Input.is_action_pressed("run"):
			state_machine.transition_to("run", {"direction": direction})
		else:
			state_machine.transition_to("walk", {"direction": direction})
		return
