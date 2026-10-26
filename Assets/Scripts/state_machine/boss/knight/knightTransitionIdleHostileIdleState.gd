extends State


func enter(_msg: Dictionary = {}) -> void:
	character.animated_sprite.play("transition_idle_hostile_idle")


func physics_update(_delta: float) -> void:
	await character.animated_sprite.animation_finished
	state_machine.transition_to("hostileidle")
