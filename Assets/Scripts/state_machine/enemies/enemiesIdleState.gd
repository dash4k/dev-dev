extends State

@export var idle_time := 1.0
var _timer := 0.0


func enter(_msg: Dictionary = {}) -> void:
	_timer = idle_time
	character.velocity.x = 0
	character.animated_sprite.play("idle")


func physics_update(delta: float) -> void:
	character.velocity.x = 0.0

	if character.can_see_player() and not character.player.is_dead and not character.at_ledge_or_wall():
		if character.attack_zone() == 0:
			state_machine.transition_to("attack")
		else:
			state_machine.transition_to("chase")
		return

	_timer -= delta
	if _timer <= 0.0:
		state_machine.transition_to("patrol")
