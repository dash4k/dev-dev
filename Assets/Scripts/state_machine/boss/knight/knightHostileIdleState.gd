extends State

const WAIT_TIME := 0.9
var _turn_timer := 0.5
var _idle_timer := 0.0
var angered := false


func enter(_msg: Dictionary = {}) -> void:
	_idle_timer = WAIT_TIME
	angered = character.angered()
	character.animated_sprite.play("hostile_idle")
	character.velocity = Vector2.ZERO


func physics_update(_delta: float) -> void:
	if character.player.is_dead:
		state_machine.transition_to("transitionhostileidleidle")
		return
	
	if angered and character.buff_cooldown.time_left <= 0.0:
		if randf() < 0.2:
			state_machine.transition_to("hostilebuff")
			return
	
	if not character.is_on_floor():
		state_machine.transition_to("hostilefall")
		return

	if (character.player_approachable() and character.facing_player()) and not character.player_in_attack_range:
		state_machine.transition_to("hostilerun", {"angered": angered})
		return

	if character.player_in_attack_range:
		if angered:
			state_machine.transition_to("lightAttack1")
		else:
			state_machine.transition_to("heavyattack1")
		return

	if _turn_timer > 0.0:
		_turn_timer -= _delta
	_idle_timer -= _delta

	if _turn_timer <= 0.0 and not character.facing_player():
		character.flip_direction()

	if _idle_timer <= 0.0 and character.player.is_on_floor():
		state_machine.transition_to("hostileteleport")
		return
