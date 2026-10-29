extends State


func enter(_msg: Dictionary = {}) -> void:
	character.velocity = Vector2.ZERO
	character.animated_sprite.play("dying")
	await EventBus.dialogue_ended
	state_machine.transition_to("death")
