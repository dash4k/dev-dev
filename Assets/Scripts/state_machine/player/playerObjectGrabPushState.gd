extends State

# Player is pushing an object (move_right input is pressed while interacting with an object)
var pushing_speed := 0.0


func enter(_msg: Dictionary = {}) -> void:
	pushing_speed = character.current_box.SPEED
	character.animated_sprite.play("object_grab_push")
	character.current_box.turn_on_interaction()
	character.standing_hitbox.disabled = false


func exit() -> void:
	character.standing_hitbox.disabled = true
	character.current_box.turn_off_interaction()


func physics_update(_delta: float) -> void:
	if not character.is_on_floor():
		state_machine.transition_to("fall")
		return

	if Input.is_action_just_pressed("interact"):
		state_machine.transition_to("idle")
		return

	if Input.is_action_just_released("move_right") or Input.is_action_just_pressed("move_left"):
		state_machine.transition_to("objectgrabidle")
		return

	character.velocity.x = pushing_speed
