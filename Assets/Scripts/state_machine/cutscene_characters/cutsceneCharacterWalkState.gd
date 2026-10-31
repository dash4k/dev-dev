extends State

const SPEED := 70.0
var target_x := 0.0
var direction := 0.0


func enter(_msg: Dictionary = {}) -> void:
	target_x = _msg.get("target", 0.0)
	direction = _msg.get("direction", 0.0)
	character.animated_sprite.play("walk")
	character.flip_character(direction)


func exit() -> void:
	EventBus.cutscene_walk_ended.emit()


func physics_update(_delta: float) -> void:
	if character.global_position.x >= target_x:
		state_machine.transition_to("idle")
		return

	character.velocity.x = direction * SPEED
