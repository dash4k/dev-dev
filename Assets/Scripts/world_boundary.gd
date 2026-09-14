extends Area2D
class_name WorldBoundary


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.teleport_to_spawn_point()
	elif body.is_in_group("enemies"):
		body.death()
