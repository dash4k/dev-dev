extends State

## Player is performing attack 2: "attack_2" input is pressed


func enter(_msg: Dictionary = {}) -> void:
	character.animated_sprite.play("attack_sword_2")
	character.attack_2 = true
	character.velocity.x = 0.0
	character.standing_hitbox.disabled = false


func exit() -> void:
	character.standing_hitbox.disabled = true
	character.end_attack()


func physics_update(_delta: float) -> void:
	if not character.attack_2:
		state_machine.transition_to("idle")
		return

	_update_hitboxes()
	_update_sfx()

func _update_hitboxes() -> void:
	var f: int = character.animated_sprite.frame
	character.sword_hitbox_1.disabled = not (f in [5, 6, 10])
	character.sword_hitbox_2.disabled = not (f in [3, 4, 10])
	character.sword_hitbox_3.disabled = not (f in [7, 8, 10, 11, 12])
	character.sword_hitbox_4.disabled = not (f in [11, 12])
	character.sword_hitbox_5.disabled = not (f in [11, 12])

func _update_sfx() -> void:
	match character.animated_sprite.frame:
		3, 7, 11:
			if not character.sfx_played:
				character.sfx_played = true
				Utils.play_sfx(character, "SWORD_SWISH", 0.95, 1.1)
		4, 8, 12:
			if not character.impact_played:
				match character.sword_clash_target():
					"enemy":
						character.impact_played = true
						Utils.play_sfx(character, "SWORD_HIT", 0.8, 1.1)
					"environment":
						character.impact_played = true
						Utils.play_sfx(character, "SWORD_CLANG", 0.7, 0.9)
