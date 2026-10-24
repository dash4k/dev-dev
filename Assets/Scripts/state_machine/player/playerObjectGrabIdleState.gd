extends State

# Player is grabbing object (interact key is pressed while on object interaction radius)


func enter(_msg: Dictionary = {}) -> void:
	character.animated_sprite.play("object_grab_idle")
	if not character.current_box.grabbed:
		character.current_box.interact_hint.hide_hint()
		character.current_box.grabbed = true
	character.velocity.x = 0
	character.velocity.y = 0
	character.standing_hitbox.disabled = false


func exit() -> void:
	character.standing_hitbox.disabled = true


func physics_update(_delta: float) -> void:
	if not character.is_on_floor():
		character.start_coyote_time()
		state_machine.transition_to("fall")
		character.current_box.grabbed = false
		return
		
	if not character.current_box:
		state_machine.transition_to("idle")
		character.current_box.grabbed = false
		return

	if Input.is_action_just_pressed("interact"):
		state_machine.transition_to("idle")
		character.current_box.grabbed = false
		return
		
	var direction := Input.get_axis("move_left", "move_right")
	if direction == 0.0:
		return

	var facing := -1.0 if character.animated_sprite.flip_h else 1.0

	if direction == facing:
		state_machine.transition_to("objectgrabpush", { "direction": direction })
	else:
		state_machine.transition_to("objectgrabpull", { "direction": direction })
