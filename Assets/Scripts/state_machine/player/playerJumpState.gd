extends State

## Player is jumping: "jump" input is pressed
var speed_multiplier := 1.0


func enter(_msg: Dictionary = {}) -> void:
	speed_multiplier = _msg.get("speed_multiplier", 1.0)
	character.velocity.y = character.JUMPING_VELOCITY
	character.animated_sprite.play("jump")
	character.jump_timer.start(0.5)
	character.jumping_timer = true
	character.standing_hitbox.disabled = false


func exit() -> void:
	character.standing_hitbox.disabled = true


func physics_update(_delta: float) -> void:
	var direction := Input.get_axis("move_left", "move_right")
	character.change_direction(direction)

	character.velocity.x = direction * character.SPEED * speed_multiplier

	if character.jumping_timer and not character.double_jump_on_cooldown and Input.is_action_just_pressed("jump"):
		state_machine.transition_to("doublejump", {"speed_multiplier": speed_multiplier})
		return

	if character.velocity.y >= 0:
		state_machine.transition_to("fall", {"speed_multiplier": speed_multiplier})
		return
