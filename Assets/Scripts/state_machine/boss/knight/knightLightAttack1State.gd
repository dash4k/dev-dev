extends State

var sfx_played := false


func enter(_msg: Dictionary = {}) -> void:
	sfx_played = false
	character.animated_sprite.play("light_attack_1")
	character.velocity = Vector2.ZERO


func exit() -> void:
	character.light_attack_collisions[0].disabled = true


func physics_update(_delta: float) -> void:
	match character.animated_sprite.frame:
		3, 4:
			character.light_attack_collisions[0].disabled = false
			if not sfx_played:
				Utils.play_sfx(character, "LIGHT_ATTACK_1", 1.1, 1.1, "SFX_BOSS", "boss")
				sfx_played = true
		_:
			character.light_attack_collisions[0].disabled = true

	await character.animated_sprite.animation_finished
	if character.player_in_attack_range:
		state_machine.transition_to("lightattack2")
		return
	else:
		state_machine.transition_to("hostileidle")
		return
