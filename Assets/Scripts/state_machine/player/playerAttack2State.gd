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
	match character.animated_sprite.frame:
			5, 6:
				character.sword_hitbox_1.disabled = false
			3, 4:
				character.sword_hitbox_2.disabled = false
			7, 8:
				character.sword_hitbox_3.disabled = false
			10:
				character.sword_hitbox_1.disabled = false
				character.sword_hitbox_2.disabled = false
				character.sword_hitbox_3.disabled = false
			11, 12:
				character.sword_hitbox_3.disabled = false
				character.sword_hitbox_4.disabled = false
				character.sword_hitbox_5.disabled = false
			_:
				character.sword_hitbox_1.disabled = true
				character.sword_hitbox_2.disabled = true
				character.sword_hitbox_3.disabled = true
				character.sword_hitbox_4.disabled = true
				character.sword_hitbox_5.disabled = true
