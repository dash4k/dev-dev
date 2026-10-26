extends State


func enter(_msg: Dictionary = {}) -> void:
	character.animated_sprite.play("light_attack_3")


func exit() -> void:
	character.light_attack_collisions[2].disabled = true
	character.light_attack_collisions[3].disabled = true


func physics_update(_delta: float) -> void:
	match character.animated_sprite.frame:
		0, 1:
			character.light_attack_collisions[2].disabled = false
		6, 7:
			character.light_attack_collisions[3].disabled = false
		_:
			character.light_attack_collisions[2].disabled = true
			character.light_attack_collisions[3].disabled = true

	await character.animated_sprite.animation_finished
	if character.player_in_attack_range:
		state_machine.transition_to("lightattack4")
		return
	else:
		state_machine.transition_to("hostileidle")
		return
