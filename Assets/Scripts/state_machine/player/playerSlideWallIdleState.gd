extends State

# Player is hanging on a wall (jump key is pressed on a slideable wall)


func enter(_msg: Dictionary = {}) -> void:
	if not character.current_wall:
		state_machine.transition_to("idle")
		return

	character.global_position.x = character.current_wall.global_position.x

	character.animated_sprite.play("wall_land")
	if character.animated_sprite.flip_h:
		character.change_direction(1.0)
	if character.current_wall.slide_type == "left":
		character.animated_sprite.flip_h = false
	elif character.current_wall.slide_type == "right":
		character.animated_sprite.flip_h = true

	character.velocity.x = 0.0
	character.velocity.y = 0.0

	character.standing_hitbox.disabled = false


func exit() -> void:
	character.standing_hitbox.disabled = true


func physics_update(_delta: float) -> void:
	character.velocity.x = 0.0
	character.velocity.y = 5.0
	
	if not character.on_slideable_wall:
		character.start_coyote_time()
		state_machine.transition_to("fall")
		return

	if Input.is_action_just_pressed("down"):
		state_machine.transition_to("slidewall")
		return

	if Input.is_action_just_pressed("jump"):
		character.wall_slide_cooldown = true
		state_machine.transition_to("jump", {"speed_multiplier": 1.0})
		return

	if Input.is_action_just_pressed("move_left") and character.current_wall.slide_type == "right":
		state_machine.transition_to("fall")
		return

	if Input.is_action_just_pressed("move_right") and character.current_wall.slide_type == "left":
		state_machine.transition_to("fall")
		return
