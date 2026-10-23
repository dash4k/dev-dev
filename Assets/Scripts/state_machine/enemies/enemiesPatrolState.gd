extends State


func enter(_msg: Dictionary = {}) -> void:
	character.animated_sprite.play("walk")


func physics_update(_delta: float) -> void:
	if character.can_see_player() and not character.player.is_dead and not character.at_ledge_or_wall():
		state_machine.transition_to("chase")
		return

	if character.at_ledge_or_wall():
		character.set_facing(-character.facing)

	character.velocity.x = character.facing * character.PATROL_SPEED
