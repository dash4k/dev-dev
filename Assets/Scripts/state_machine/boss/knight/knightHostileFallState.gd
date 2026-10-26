extends State


func enter(_msg: Dictionary = {}) -> void:
	character.animated_sprite.play("hostile_fall")


func physics_update(_delta: float) -> void:
	if character.is_on_floor():
		state_machine.transition_to("hostileidle")
		return
