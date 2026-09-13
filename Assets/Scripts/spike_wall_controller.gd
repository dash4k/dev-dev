extends Node
class_name SpikeWallController

@export var path_time := 1.0
@export var stagger_delay := 0.15
@export var pause_at_bottom := 0.0
@export var ease_type: Tween.EaseType = Tween.EASE_OUT
@export var transition: Tween.TransitionType = Tween.TRANS_QUAD
@export var extend_together := false
@export var retract_together := false

var path_follows: Array[PathFollow2D] = []


func _ready() -> void:
	_collect_path_follows()
	move_sequence()


func _collect_path_follows() -> void:
	for child in get_children():
		if child is Path2D:
			var pf := child.get_node_or_null("PathFollow2D")
			if pf:
				path_follows.append(pf)


func move_sequence() -> void:
	var tween := get_tree().create_tween().set_loops()

	if extend_together:
		tween.set_parallel(true)
		for i in path_follows.size():
			var pf := path_follows[i]
			tween.tween_property(pf, "progress_ratio", 1.0, path_time) \
				.set_ease(ease_type) \
				.set_trans(transition)
	else:
		tween.set_parallel(true)
		for i in path_follows.size():
			var pf := path_follows[i]
			tween.tween_property(pf, "progress_ratio", 1.0, path_time) \
				.set_delay(i * stagger_delay) \
				.set_ease(ease_type) \
				.set_trans(transition)

	tween.chain()

	if pause_at_bottom > 0.0:
		tween.tween_interval(pause_at_bottom)

	if retract_together:
		tween.set_parallel(true)
		for i in path_follows.size():
			var pf := path_follows[i]
			tween.tween_property(pf, "progress_ratio", 0.0, path_time) \
				.set_ease(ease_type) \
				.set_trans(transition)
	else:
		tween.set_parallel(true)
		for i in path_follows.size():
			var pf := path_follows[i]
			tween.tween_property(pf, "progress_ratio", 0.0, path_time) \
				.set_delay(i * stagger_delay) \
				.set_ease(ease_type) \
				.set_trans(transition)
