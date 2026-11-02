extends State

var sfx_1_played := false
var sfx_2_played := false

func enter(_msg: Dictionary = {}) -> void:
	sfx_1_played = false
	sfx_2_played = false
	character.animated_sprite.play("light_attack_3")


func exit() -> void:
	character.light_attack_collisions[2].disabled = true
	character.light_attack_collisions[3].disabled = true


func physics_update(_delta: float) -> void:
	match character.animated_sprite.frame:
		0:
			if not sfx_1_played:
				sfx_1_played = true
				Utils.play_sfx(character, "LIGHT_ATTACK_3_1", 0.9, 1.1, "SFX_BOSS", "boss")
		0, 1:
			character.light_attack_collisions[2].disabled = false
		5:
			if not sfx_2_played:
				sfx_2_played = true
				Utils.play_sfx(character, "LIGHT_ATTACK_3_2", 0.9, 1.1, "SFX_BOSS", "boss")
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
