extends State

## Player is falling: velocity.y >= 0
var speed_multiplier := 1.0


func enter(_msg: Dictionary = {}) -> void:
	speed_multiplier = _msg.get("speed_multiplier", 1.0)
	character.animated_sprite.play("fall")
	character.standing_hitbox.disabled = false


func exit() -> void:
	if not character.get_collision_mask_value(5):
		character.set_collision_mask_value(5, true)
	character.standing_hitbox.disabled = true


func physics_update(_delta: float) -> void:
	if Input.is_action_just_pressed("jump"):
		if character.on_slideable_wall and not character.wall_slide_cooldown:
			state_machine.transition_to("slidewallidle")
			return
		if character.on_traverse_area:
			state_machine.transition_to("traverseclimbidle")
			return
		if character.at_ledge_top:
			state_machine.transition_to("ledgeclimb")
			return
		if character.on_coyote_time:
			state_machine.transition_to("jump", {"speed_multiplier": 1.0})
			return

	if character.on_ladder and (Input.is_action_pressed("jump") or Input.is_action_pressed("down")):
		state_machine.transition_to("climb")
		return

	var direction := Input.get_axis("move_left", "move_right")
	character.change_direction(direction)

	character.velocity.x = direction * character.SPEED * speed_multiplier

	if character.velocity.y > 500.0:
		character.landing = true
		return

	if not character.is_on_floor():
		return

	if character.landing:
		state_machine.transition_to("land")
		return

	if direction == 0:
		state_machine.transition_to("idle")
	elif Input.is_action_pressed("run"):
		state_machine.transition_to("run")
	else:
		state_machine.transition_to("walk")
