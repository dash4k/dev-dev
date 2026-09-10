extends State

## Enemy is attacking player: player is on the radius of enemy's attack hitbox range


func enter(_msg: Dictionary = {}) -> void:
	character.velocity.x = 0
	character.animated_sprite.play("attack")
	if not character.is_facing_player():
		character.animated_sprite.flip_h = !character.animated_sprite.flip_h
	character.attacking = true
	character.alert()


func exit() -> void:
	character.main_attack_hitbox.disabled = true


func physics_update(_delta: float) -> void:
	if character.attacking:
		return

	if not character.player.is_on_floor():
		state_machine.transition_to("idle")
		return

	if character.dist_to_hitbox <= character.attack_range:
		return
	elif (character.dist_to_hitbox <= character.detection_range and not (character.player.crouching and not character.is_facing_player())) or character.alerted or (character.dist_to_body <= character.hitbox_range and not character.alerted):
		state_machine.transition_to("chase")
		return
	else:
		state_machine.transition_to("idle")
		return
