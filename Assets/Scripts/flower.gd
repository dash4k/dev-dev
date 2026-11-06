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


func _on_player_detector_area_shape_entered(_area_rid: RID, _area: Area2D, _area_shape_index: int, _local_shape_index: int) -> void:
	interact_hint.show_hint()


func _on_player_detector_area_shape_exited(_area_rid: RID, _area: Area2D, _area_shape_index: int, _local_shape_index: int) -> void:
	interact_hint.hide_hint()
