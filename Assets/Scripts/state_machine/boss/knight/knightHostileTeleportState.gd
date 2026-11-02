extends State


func enter(_msg: Dictionary = {}) -> void:
	character.animated_sprite.play("vanish")
	
	var player = character.player
	character.global_position.x = player.global_position.x
	character.global_position.y += _get_feet_y(player.standing_hitbox) - _get_feet_y(character.collision_shape_2d)
	character.velocity = Vector2.ZERO

	await get_tree().physics_frame
	character.animated_sprite.play("hostile_land")
	Utils.play_sfx(character, "TELEPORT", 0.9, 1.1, "SFX_BOSS", "boss")
	await character.animated_sprite.animation_finished
	state_machine.transition_to("hostileidle")


func _get_feet_y(shape_node: CollisionShape2D) -> float:
	var capsule := shape_node.shape as CapsuleShape2D
	return shape_node.global_position.y + capsule.height * 0.5 * absf(shape_node.global_scale.y)
