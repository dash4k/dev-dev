extends State

@export var arrive_distance := 8.0
@export var look_around_time := 2.0

var _arrived := false
var _timer := 0.0
var _turn_timer := 0.0


func enter(_msg: Dictionary = {}) -> void:
	_arrived = false
	_timer = look_around_time
	_turn_timer = 0.0
	character.animated_sprite.play("walk")


func physics_update(_delta: float) -> void:
	if character.can_see_player() and not character.at_ledge_or_wall():
		state_machine.transition_to("chase")
		return

	if not _arrived:
		var dx = character.last_known_position.x - character.global_position.x
		var dir := int(signf(dx))
		if absf(dx) <= arrive_distance or character.would_fall_or_hit_wall(dir):
			_arrived = true
			state_machine.transition_to("idle")
			return
		else:
			character.set_facing(dir)
			character.velocity.x = character.facing * character.SPEED
	else:
		character.velocity.x = 0.0
		_timer -= _delta
		_turn_timer -= _delta
		if _turn_timer <= 0.0:
			character.set_facing(-character.facing)
			_turn_timer = 0.6
		if _timer <= 0.0:
			state_machine.transition_to("patrol")
