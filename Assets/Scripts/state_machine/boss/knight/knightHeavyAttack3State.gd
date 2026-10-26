extends State


func enter(_msg: Dictionary = {}) -> void:
	character.animated_sprite.play("heavy_attack_3")
	character.velocity = Vector2.ZERO


func exit() -> void:
	character.heavy_attack_collisions[2].disabled = true


func physics_update(_delta: float) -> void:
	match character.animated_sprite.frame:
		5, 6:
			character.heavy_attack_collisions[2].disabled = false
		_:
			character.heavy_attack_collisions[2].disabled = true

	await character.animated_sprite.animation_finished
	state_machine.transition_to("hostileidle")
	return
