extends State

## Player is jumping: "jump" input is pressed
var speed_multiplier := 1.0


func enter(_msg: Dictionary = {}) -> void:
	if character.on_coyote_time:
		character.stop_coyote_time()
	speed_multiplier = _msg.get("speed_multiplier", 1.0)
	character.velocity.y = character.JUMPING_VELOCITY
	character.animated_sprite.play("jump")
	character.jump_timer.start(0.5)
	character.jumping_timer = true
	character.standing_hitbox.disabled = false
	Utils.play_sfx(character, "JUMPING", 0.5, 0.6)


func exit() -> void:
	character.standing_hitbox.disabled = true


func physics_update(_delta: float) -> void:
	var direction := Input.get_axis("move_left", "move_right")
	character.change_direction(direction)

	character.velocity.x = direction * character.SPEED * speed_multiplier

	if Input.is_action_just_pressed("jump"):
		if character.on_traverse_area:
			state_machine.transition_to("traverseclimbidle")
			return
		if character.at_ledge_top:
			state_machine.transition_to("ledgeclimb")
			return
		elif character.jumping_timer and not character.double_jump_on_cooldown:
			state_machine.transition_to("doublejump", {"speed_multiplier": speed_multiplier})
			return

	if character.velocity.y >= 0:
		state_machine.transition_to("fall", {"speed_multiplier": speed_multiplier})
		return
