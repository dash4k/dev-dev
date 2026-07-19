extends State

## Player is landing: velocity.y reaches 500 or more


func enter(_msg: Dictionary = {}) -> void:
	character.animated_sprite.play("land")
	character.velocity.x = 0
	character.velocity.y = 0


func physics_update(_delta: float) -> void:
	if character.landing:
		return
	else:
		state_machine.transition_to("idle")
		return
