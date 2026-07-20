extends State

## Enemy is idling: nothing is happening


func enter(_msg: Dictionary = {}) -> void:
	character.velocity.x = 0
	character.animated_sprite.play("idle")


func physics_update(_delta: float) -> void:
	if not character.player.is_on_floor():
		return

	if character.dist_to_hitbox <= character.attack_range:
		state_machine.transition_to("attack")
		return
	elif (character.dist_to_hitbox <= character.detection_range and not (character.player.crouching and not character.is_facing_player())) or character.alerted or (character.dist_to_body <= character.hitbox_range and not character.alerted):
		state_machine.transition_to("chase")
		return
	else:
		return
