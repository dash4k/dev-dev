extends StaticBody2D

@export_enum("carnation", "tulip") var flower_type: String = "carnation"
@onready var interact_hint: Control = $InteractHint
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D


func _ready() -> void:
	_setup_animation()


func grabbed() -> void:
	GameManager.add_flower(flower_type)
	queue_free()


func _setup_animation() -> void:
	match flower_type.to_lower():
		"carnation":
			animated_sprite.play("carnation")
		"tulip":
			animated_sprite.play("tulip")


func _on_player_detector_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		interact_hint.show_hint()


func _on_player_detector_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		interact_hint.hide_hint()
