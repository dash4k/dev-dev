extends State


func enter(_msg: Dictionary = {}) -> void:
	character.velocity = Vector2.ZERO
	character.animated_sprite.play("idle")
