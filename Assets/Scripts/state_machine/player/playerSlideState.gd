extends State

## Player is sliding: crouch input is pressed while player is currently running
var initial_direction := 0.0


func enter(_msg: Dictionary = {}) -> void:
	character.animated_sprite.play("slide")
	initial_direction = _msg.get("direction", 0.0)
	character.velocity.x = initial_direction * character.SPEED * character.SLIDING_SPEED_MULTIPLIER
	character.trigger_sliding()
	character.ducking_hitbox.disabled = false
	character.sliding_hitbox.disabled = false


func exit() -> void:
	character.ducking_hitbox.disabled = true
	character.sliding_hitbox.disabled = true


func physics_update(_delta: float) -> void:
	if not character.is_on_floor():
		character.start_coyote_time()
		state_machine.transition_to("fall")
		return

	if character.sliding:
		character.velocity.x = move_toward(character.velocity.x, 0, character.SLIDING_SPEED_MULTIPLIER * _delta)
	else:
		character.landing = true
		state_machine.transition_to("land")
