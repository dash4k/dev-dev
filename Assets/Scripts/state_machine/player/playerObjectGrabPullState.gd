extends State

# Player is pulling an object (move_left input is pressed while interacting with an object)
var pulling_speed := 0.0
var pulling_direction := 0.0


func enter(_msg: Dictionary = {}) -> void:
	pulling_speed = character.current_box.SPEED
	pulling_direction = _msg.get("direction")
	character.animated_sprite.play("object_grab_pull")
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
		character.current_box.grabbed = false
		return

	if not character.current_box:
		state_machine.transition_to("idle")
		character.current_box.grabbed = false
		character.turn_off_interaction_box()
		return

	if not character.current_box.interacting:
		state_machine.transition_to("idle")
		character.current_box.grabbed = false
		character.turn_off_interaction()
		return

	if Input.is_action_just_pressed("interact"):
		state_machine.transition_to("idle")
		character.current_box.grabbed = false
		return

	var direction := Input.get_axis("move_left", "move_right")

	if direction == 0.0 or sign(direction) != sign(pulling_direction):
		state_machine.transition_to("objectgrabidle")
		return

	character.velocity.x = pulling_speed * pulling_direction
	character.current_box.velocity.x = character.velocity.x
