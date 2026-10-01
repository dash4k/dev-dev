extends State

## Enemy was hitted by player: take_damage() is called by player


func enter(_msg: Dictionary = {}) -> void:
	character.hurting = true
	character.animated_sprite.play("hurt")


func physics_update(_delta) -> void:
	if character.hurting:
		return
	else:
		state_machine.transition_to("search")
		return
