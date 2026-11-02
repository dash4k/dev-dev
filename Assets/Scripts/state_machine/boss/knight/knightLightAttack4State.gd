extends State

var sfx_1_played := false
var sfx_2_played := false


func enter(_msg: Dictionary = {}) -> void:
	sfx_1_played = false
	sfx_2_played = false
	character.animated_sprite.play("light_attack_4")


func exit() -> void:
	character.light_attack_collisions[4].disabled = true


func physics_update(_delta: float) -> void:
	match character.animated_sprite.frame:
		1:
			if not sfx_1_played:
				sfx_1_played = true
				Utils.play_sfx(character, "LIGHT_ATTACK_4_1", 0.9, 1.1, "SFX_BOSS", "boss")
		2:
			if not sfx_2_played:
				sfx_2_played = true
				Utils.play_sfx(character, "LIGHT_ATTACK_4_2", 0.9, 1.1, "SFX_BOSS", "boss")
		2, 3, 4, 5, 6, 7:
			character.light_attack_collisions[4].disabled = false
		_:
			character.light_attack_collisions[4].disabled = true

	await character.animated_sprite.animation_finished
	state_machine.transition_to("hostileidle")
	return
