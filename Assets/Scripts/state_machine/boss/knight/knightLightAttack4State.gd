extends State


func enter(_msg: Dictionary = {}) -> void:
	character.animated_sprite.play("light_attack_4")


func exit() -> void:
	character.light_attack_collisions[4].disabled = true


func physics_update(_delta: float) -> void:
	match character.animated_sprite.frame:
		2, 3, 4, 5, 6, 7:
			character.light_attack_collisions[4].disabled = false
		_:
			character.light_attack_collisions[4].disabled = true

	await character.animated_sprite.animation_finished
	state_machine.transition_to("hostileidle")
	return
