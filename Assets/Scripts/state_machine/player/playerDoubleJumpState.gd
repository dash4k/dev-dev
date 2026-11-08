extends State

## Player is double jumping: "jump" input is pressed twice in a short duration
var speed_multiplier := 1.0


func enter(_msg: Dictionary = {}) -> void:
	speed_multiplier = _msg.get("speed_multiplier", 1.0)
	character.animated_sprite.play("jump_double")
	character.velocity.y = character.JUMPING_VELOCITY * character.DOUBLE_JUMPING_VELOCITY_MULTIPLIER
	character.standing_hitbox.disabled = false
	Utils.play_sfx(character, "DOUBLE_JUMPING", 0.5, 0.7)


func exit() -> void:
	character.double_jump_on_cooldown = true
	character.double_jump_cooldown.start(10)
	EventBus.cooldown_started.emit("double_jump", character.double_jump_cooldown.wait_time)
	character.standing_hitbox.disabled = true


func physics_update(_delta: float) -> void:
	if Input.is_action_just_pressed("jump"):
		if character.on_traverse_area:
			state_machine.transition_to("traverseclimbidle")
			return
		if character.at_ledge_top:
			state_machine.transition_to("ledgeclimb")
			return

	var direction := Input.get_axis("move_left", "move_right")
	character.change_direction(direction)

	character.velocity.x = direction * character.SPEED * speed_multiplier

	if character.velocity.y >= 0:
		state_machine.transition_to("fall")
		return
