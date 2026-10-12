extends State

## Player is dead: hp reaches 0


func enter(_msg: Dictionary = {}) -> void:
	character.animated_sprite.play("death")
	character.velocity.x = 0.0
	character.ducking_hitbox.disabled = false


func exit() -> void:
	character.ducking_hitbox.disabled = true


func physics_update(_delta: float) -> void:
	if not GameManager.game_over:
		GameManager.game_over = true
		GameManager.toggle_game_over()
	return
