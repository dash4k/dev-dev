extends State


func enter(_msg: Dictionary = {}) -> void:
	character.animated_sprite.play("idle_flower")
	if state_machine.current_state != state_machine.initial_state:
		state_machine.initial_state = state_machine.states["idleflower"]
