extends State

## Enemy is chasing player: player is on the radius of enemy's detection range


func enter(_msg: Dictionary = {}) -> void:
	character.animated_sprite.play("walk")


func physics_update(_delta: float) -> void:
	if (absf(character.global_position.y - character.player.global_position.y) > 10.0 and character.player.on_ladder) or absf(character.global_position.y - character.player.global_position.y) > 60.0:
		state_machine.transition_to("idle")
		return

	var dx = character.player.global_position.x - character.attack_hitboxes.global_position.x
	var direction_x = sign(dx)
	character.velocity.x = direction_x * character.SPEED
	character.animated_sprite.flip_h = direction_x < 0
	if abs(dx) - character.hitbox_range > 2: # 2 is the min value before dead lock occurs
		character.attack_hitboxes.position.x = -abs(character.attack_hitboxes.position.x) if direction_x < 0 else abs(character.attack_hitboxes.position.x)

	if character.dist_to_hitbox <= character.attack_range:
		state_machine.transition_to("attack")
		return
	elif (character.dist_to_hitbox <= character.detection_range and not (character.player.crouching and not character.is_facing_player())) or character.alerted or (character.dist_to_body <= character.hitbox_range and not character.alerted):
		return
	else:
		state_machine.transition_to("idle")
		return
