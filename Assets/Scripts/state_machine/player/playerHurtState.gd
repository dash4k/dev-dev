extends State

## Player was hitted by an enemy: take_damage() is called by an enemy


func enter(_msg: Dictionary = {}) -> void:
	character.hurting = true
	character.animated_sprite.play("hurt")
	character.standing_hitbox.disabled = false


func exit() -> void:
	character.standing_hitbox.disabled = true


func physics_update(_delta) -> void:
	if not character.is_on_floor():
		character.start_coyote_time()
		state_machine.transition_to("fall")
		return

	if character.hurting:
		return
	else:
		state_machine.transition_to("idle")
		return
