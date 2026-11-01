extends State

## Player is performing attack type 1: "attack_1" is pressed


func enter(_msg: Dictionary = {}) -> void:
	character.animated_sprite.play("attack_sword_1")
	character.attack_1 = true
	character.velocity.x = 0.0
	character.standing_hitbox.disabled = false


func exit() -> void:
	character.standing_hitbox.disabled = true
	character.end_attack()


func physics_update(_delta) -> void:
	if not character.attack_1:
		state_machine.transition_to("idle")
		return

	_update_hitboxes()
	_update_sfx()

func _update_hitboxes() -> void:
	var f: int = character.animated_sprite.frame
	character.sword_hitbox_1.disabled = not (f in [4, 5, 6, 8])
	character.sword_hitbox_2.disabled = true
	character.sword_hitbox_3.disabled = not (f in [9, 10, 12, 13])
	character.sword_hitbox_4.disabled = true
	character.sword_hitbox_5.disabled = true

func _update_sfx() -> void:
	match character.animated_sprite.frame:
		2:
			if not character.sfx_played:
				character.sfx_played = true
				Utils.play_sfx(character, "SWORD_STAB", 1, 1.2)
		7, 11:
			if not character.sfx_played:
				character.sfx_played = true
				Utils.play_sfx(character, "SWORD_SWISH", 0.7, 0.9)
		5, 6, 10, 13:
			if not character.impact_played:
				match character.sword_clash_target():
					"enemy":
						character.impact_played = true
						Utils.play_sfx(character, "SWORD_HIT", 0.7, 1.1)
					"environment":
						character.impact_played = true
						Utils.play_sfx(character, "SWORD_CLANG", 0.7, 0.9)
