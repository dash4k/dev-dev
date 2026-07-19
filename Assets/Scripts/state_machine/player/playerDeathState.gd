extends State

## Player is dead: hp reaches 0


func enter(_msg: Dictionary = {}) -> void:
	character.animated_sprite.play("death")
	character.velocity.x = 0
	character.velocity.y = 0


func physics_update(_delta: float) -> void:
	return
