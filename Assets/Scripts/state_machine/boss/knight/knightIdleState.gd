extends State

const WAIT_TIME := 1.0
var _timer := 0.0


func enter(_msg: Dictionary = {}) -> void:
	_timer = WAIT_TIME
	character.animated_sprite.play("idle")
	character.velocity = Vector2.ZERO


func physics_update(_delta: float) -> void:
	if _timer <= 0.0:
		if character.player and not character.player.is_dead:
			if not character.facing_player():
				character.flip_direction()
				return
			else:
				state_machine.transition_to("transitionidlehostileidle")
				return
	_timer -= _delta
