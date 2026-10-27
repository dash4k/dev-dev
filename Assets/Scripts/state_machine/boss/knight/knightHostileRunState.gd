extends State

const ANGERED_SPEED_MULTIPLIER := 2.0
var angered := false


func enter(_msg: Dictionary = {}) -> void:
	angered = _msg.get("angered", false)
	character.animated_sprite.play("hostile_run")


func physics_update(_delta: float) -> void:
	if not character.is_on_floor():
		state_machine.transition_to("hostilefall")
		return

	var dx = absf(character.player.global_position.x - character.global_position.x)
	if (dx < character.FACING_DEADZONE and character.player_in_attack_range) or not character.player_approachable() or not character.facing_player():
		state_machine.transition_to("hostileidle")
		return

	character.velocity.x = character.direction * character.SPEED * ANGERED_SPEED_MULTIPLIER if angered else character.direction * character.SPEED 
