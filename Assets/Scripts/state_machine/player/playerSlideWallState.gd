extends State

# Player is sliding on a wall (jump down is pressed while on slidewallidle state)


func enter(_msg: Dictionary = {}) -> void:
	if not character.current_wall:
		state_machine.transition_to("idle")
		return

	character.animated_sprite.play("wall_slide")
	if character.current_wall.slide_type == "left":
		character.animated_sprite.flip_h = false
	elif character.current_wall.slide_type == "right":
		character.animated_sprite.flip_h = true

	character.standing_hitbox.disabled = false


func exit() -> void:
	character.standing_hitbox.disabled = true


func physics_update(_delta: float) -> void:
	if not character.on_slideable_wall:
		character.start_coyote_time()
		state_machine.transition_to("fall")
		return

	if Input.is_action_pressed("down"):
		character.velocity.y = character.SPEED
	else:
		state_machine.transition_to("slidewallidle")
		return
