extends State

var direction := 0.0

func enter(_msg: Dictionary = {}) -> void:
	direction = _msg.get("direction", 0.0)
	if !direction:
		state_machine.transition_to("traverseclimbidle")
		return

	character.velocity.y = 0.0
	character.animated_sprite.play("traverse_climb")
	if direction < 0.0:
		character.animated_sprite.flip_h = true
	elif direction > 0.0:
		character.animated_sprite.flip_h = false
	character.traversing = true

	character.standing_hitbox.disabled = false


func exit() -> void:
	character.standing_hitbox.disabled = true


func physics_update(_delta: float) -> void:
	if character.traversing:	
		var pulling = character.animated_sprite.frame in character.PULL_FRAMES
		if pulling:
			character.velocity.x = direction * character.SPEED * character.TRAVERSE_SPEED_MULTIPLIER
		else:
			character.velocity.x = 0.0
	else:
		state_machine.transition_to("traverseclimbidle")
		return
	character.velocity.y = 0.0
