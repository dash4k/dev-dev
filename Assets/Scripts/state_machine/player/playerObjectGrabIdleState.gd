extends State

# Player is grabbing object (interact key is pressed while on object interaction radius)


func enter(_msg: Dictionary = {}) -> void:
	character.animated_sprite.play("object_grab_idle")
	character.velocity.x = 0
	character.velocity.y = 0
	character.standing_hitbox.disabled = false


func exit() -> void:
	character.standing_hitbox.disabled = true


func physics_update(_delta: float) -> void:
	if not character.is_on_floor():
		character.start_coyote_time()
		state_machine.transition_to("fall")
		return
		
	if not character.current_box:
		state_machine.transition_to("idle")
		return

	if Input.is_action_just_pressed("interact"):
		state_machine.transition_to("idle")
		return

	if Input.is_action_just_pressed("move_left"):
		state_machine.transition_to("objectgrabpull")
		return

	if Input.is_action_just_pressed("move_right"):
		state_machine.transition_to("objectgrabpush")
		return
