extends State


func enter(_msg: Dictionary = {}) -> void:
	character.animated_sprite.play("give_flower")
	await character.animated_sprite.animation_finished
	EventBus.cutscene_action_ended.emit()
	state_machine.transition_to("idle")
