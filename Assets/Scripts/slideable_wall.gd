extends Area2D

@export_enum("left", "right") var slide_type: String = "left"
@onready var guide: Control = $ArrowHintDown
var shape: CollisionShape2D = null


func _ready() -> void:
	for child in get_children():
		if child is CollisionShape2D:
			shape = child
			break
	if shape == null or not (shape.shape is RectangleShape2D):
		push_warning("Ladder needs a CollisionShape2D with a RectangleShape2D")
		return

	var rect_size: Vector2 = shape.shape.size * shape.scale
	var half := rect_size * 0.5

	guide.size = Vector2(guide.size.x, rect_size.y)

	var top := shape.position.y - half.y
	match slide_type:
		"right":
			guide.position = Vector2(shape.position.x - half.x, top)
		"left":
			guide.position = Vector2(shape.position.x + half.x - guide.size.x, top)


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		guide.modulate.a = 1.0
		create_tween().tween_property(guide, "modulate:a", 0.0, 0.1)


func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		if not body.on_slideable_wall:
			guide.modulate.a = 0.0
			create_tween().tween_property(guide, "modulate:a", 1.0, 0.5)
