extends Area2D

@export var dialogues: Array[DialogueLine] = []


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		GameManager.add_dialogues(self, dialogues)
