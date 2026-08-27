extends State

# Player is idling with pistol (seconds after player was shooting)


func enter(_msg: Dictionary = {}) -> void:
	character.animated_sprite.play("pistol_idle")
	character.standing_hitbox.disabled = false


func exit() -> void:
	character.standing_hitbox.disabled = true


func physics_update(_delta: float) -> void:
	if not character.aiming:
		state_machine.transition_to("idle")
		return
	
	var direction = Input.get_axis("move_left", "move_right")
	character.change_direction(direction)
	
	if Input.is_action_pressed("shoot"):
		state_machine.transition_to("pistolshoot")
