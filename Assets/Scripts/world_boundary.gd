extends Area2D
class_name WorldBoundary


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.take_damage(body.hp_max)
	elif body.is_in_group("enemies"):
		body.death()
