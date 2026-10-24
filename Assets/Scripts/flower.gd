extends StaticBody2D

@export_enum("carnation", "tulip") var flower_type: String = "carnation"
@onready var interact_hint: Control = $InteractHint


func grabbed() -> void:
	queue_free()


func _on_player_detector_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		interact_hint.show_hint()


func _on_player_detector_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		interact_hint.hide_hint()
