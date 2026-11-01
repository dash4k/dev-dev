extends Node

const AUDIO_FADE_TIME: float = 0.5


func get_global_rectangle_rect(area: Area2D) -> Rect2:
	var shape_node: CollisionShape2D = area.get_node("CollisionShape2D")
	var rect_shape := shape_node.shape as RectangleShape2D
	var size := rect_shape.size * shape_node.global_scale.abs()
	var top_left := shape_node.global_position - size * 0.5
	return Rect2(top_left, size)


func finish_timer(root: Node) -> void:
	var timers := root.find_children("*", "Timer", true, false)
	if timers.is_empty():
		return

	for timer in timers:
		timer.stop()
		timer.timeout.emit()


func fade_bus(bus_name: String, to_db: float, time: float = AUDIO_FADE_TIME) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	var tween := create_tween()
	tween.tween_method(
		func(v: float): AudioServer.set_bus_volume_db(idx, linear_to_db(v)),
		db_to_linear(AudioServer.get_bus_volume_db(idx)),
		db_to_linear(to_db),
		time
	)
	await tween.finished
