extends State


func enter(_msg: Dictionary = {}) -> void:
	character.animated_sprite.play("heavy_attack_2")
	character.velocity = Vector2.ZERO


func exit() -> void:
	character.heavy_attack_collisions[1].disabled = true


func physics_update(_delta: float) -> void:
	match character.animated_sprite.frame:
		1, 2:
			character.heavy_attack_collisions[1].disabled = false
		_:
			character.heavy_attack_collisions[1].disabled = true

	await character.animated_sprite.animation_finished
	if character.player_in_attack_range:
		state_machine.transition_to("heavyattack3")
		return
	else:
		state_machine.transition_to("hostileidle")
		return
