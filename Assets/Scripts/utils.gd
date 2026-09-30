extends Node


func get_global_rectangle_rect(area: Area2D) -> Rect2:
	var shape_node: CollisionShape2D = area.get_node("CollisionShape2D")
	var rect_shape := shape_node.shape as RectangleShape2D
	var size := rect_shape.size * shape_node.global_scale.abs()
	var top_left := shape_node.global_position - size * 0.5
	return Rect2(top_left, size)
