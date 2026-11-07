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


func play_sfx(root: Node, sfx_name: String, pitch_variation_start: float = 1.0, pitch_variation_end: float = 1.0, bus_name: String = "SFX", source: String = "player") -> void:
	var stream: AudioStream = null
	match source.to_lower():
		"player":
			stream = Constants.PLAYER_SFX.get(sfx_name)
		"boss":
			stream = Constants.BOSS_SFX.get(sfx_name)
		"enemy":
			stream = Constants.ENEMY_SFX.get(sfx_name)
		_:
			push_error("SFX: no source named '%s'" % source)
			return
	if not stream:
		return
	var p := AudioStreamPlayer2D.new()
	p.stream = stream
	p.pitch_scale = randf_range(pitch_variation_start, pitch_variation_end)
	p.bus = bus_name
	root.add_child(p)
	p.finished.connect(p.queue_free)
	p.play()
