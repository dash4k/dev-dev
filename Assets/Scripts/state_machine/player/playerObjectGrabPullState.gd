extends State

# Player is pulling an object (move_left input is pressed while interacting with an object)
var pulling_speed := 0.0


func enter(_msg: Dictionary = {}) -> void:
	pulling_speed = character.current_box.SPEED
	character.animated_sprite.play("object_grab_pull")
	character.change_direction(1.0)
	character.current_box.turn_on_interaction()
	character.standing_hitbox.disabled = false
	character.head_hitbox.disabled = false


func exit() -> void:
	character.standing_hitbox.disabled = true
	character.head_hitbox.disabled = true
	character.velocity.x = 0.0
	if character.current_box:
		character.current_box.velocity.x = 0.0
		character.current_box.turn_off_interaction()


func physics_update(_delta: float) -> void:
	if not character.is_on_floor():
		character.start_coyote_time()
		state_machine.transition_to("fall")
		return

	if not character.current_box:
		state_machine.transition_to("idle")
		character.turn_off_interaction_box()
		return

	if not character.current_box.interacting:
		state_machine.transition_to("idle")
		character.turn_off_interaction()
		return

	if Input.is_action_just_pressed("interact"):
		state_machine.transition_to("idle")
		return

	if Input.is_action_just_released("move_left") or Input.is_action_just_pressed("move_right"):
		state_machine.transition_to("objectgrabidle")
		return

	character.velocity.x = pulling_speed * -1
	character.current_box.velocity.x = character.velocity.x
