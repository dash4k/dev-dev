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
	match character.animated_sprite.frame:
		4, 5, 6, 8:
			character.sword_hitbox_1.disabled = false
		9, 10, 12, 13:
			character.sword_hitbox_3.disabled = false
		_:
			character.sword_hitbox_1.disabled = true
			character.sword_hitbox_2.disabled = true
			character.sword_hitbox_3.disabled = true
			character.sword_hitbox_4.disabled = true
			character.sword_hitbox_5.disabled = true
