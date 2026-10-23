extends State

## Enemy is chasing player: player is on the radius of enemy's detection range


func enter(_msg: Dictionary = {}) -> void:
	character.animated_sprite.play("walk")


func physics_update(_delta: float) -> void:
	if not character.can_see_player():
		state_machine.transition_to("search")
		return

	character.last_known_position = character.player.global_position

	var dx: float = character.player.global_position.x - character.global_position.x
	if absf(dx) > 6.0:
		character.set_facing(int(signf(dx)))

	match character.attack_zone():
		0:
			state_machine.transition_to("attack")
		-1:
			var back = -character.facing
			if character.would_fall_or_hit_wall(back):
				character.velocity.x = 0.0
			else:
				character.velocity.x = back * character.SPEED * 0.6
		_:
			if character.would_fall_or_hit_wall(character.facing):
				character.velocity.x = 0.0
				state_machine.transition_to("search")
				return
			character.velocity.x = character.facing * character.SPEED
