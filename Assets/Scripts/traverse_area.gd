extends Area2D

@export var exit_areas: Array[CollisionShape2D] = []
@onready var guide: Control = $ArrowHintHorizontal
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

	guide.size = Vector2(rect_size.x, guide.size.y)
	guide.position = Vector2(shape.position.x - guide.size.x * 0.5, shape.position.y - guide.size.y * 0.5)


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		guide.modulate.a = 1.0
		create_tween().tween_property(guide, "modulate:a", 0.0, 0.1)


func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		if not body.on_traverse_area:
			guide.modulate.a = 0.0
			create_tween().tween_property(guide, "modulate:a", 1.0, 0.5)
