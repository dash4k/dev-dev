extends State

## Player is dead: hp reaches 0


func enter(_msg: Dictionary = {}) -> void:
	character.animated_sprite.play("death")
	character.velocity.x = 0.0
	character.ducking_hitbox.disabled = false
	if not GameManager.game_over:
		GameManager.game_over = true
		GameManager.toggle_game_over()
	await character.animated_sprite.animation_finished
	character.process_mode = Node.PROCESS_MODE_DISABLED


func exit() -> void:
	character.ducking_hitbox.disabled = true
