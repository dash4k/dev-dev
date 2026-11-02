extends State

var sfx_played := false


func enter(_msg: Dictionary = {}) -> void:
	sfx_played = false
	character.animated_sprite.play("heavy_attack_3")
	character.velocity = Vector2.ZERO


func exit() -> void:
	character.heavy_attack_collisions[2].disabled = true


func physics_update(_delta: float) -> void:
	match character.animated_sprite.frame:
		4:
			if not sfx_played:
				sfx_played = true
				Utils.play_sfx(character, "HEAVY_ATTACK_3", 0.9, 1.1, "SFX_BOSS", "boss")
		5, 6:
			character.heavy_attack_collisions[2].disabled = false
		_:
			character.heavy_attack_collisions[2].disabled = true

	await character.animated_sprite.animation_finished
	state_machine.transition_to("hostileidle")
	return
