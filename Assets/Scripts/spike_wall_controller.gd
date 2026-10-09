extends Node
class_name SpikeWallController

@export var path_in_time := 1.0
@export var path_out_time := 1.0
@export var stagger_in_delay := 0.15
@export var stagger_out_delay := 0.15
@export var pause_at_bottom := 1.0
@export var pause_at_top := 1.0
@export var in_ease_type: Tween.EaseType = Tween.EASE_IN
@export var out_ease_type: Tween.EaseType = Tween.EASE_OUT
@export var in_transition: Tween.TransitionType = Tween.TRANS_CUBIC
@export var out_transition: Tween.TransitionType = Tween.TRANS_QUAD
@export var extend_together := false
@export var retract_together := false

@onready var timer: Timer = $Timer

var path_follows: Array[PathFollow2D] = []
var tween: Tween

func _ready() -> void:
	_collect_path_follows()
	move_sequence()


func _collect_path_follows() -> void:
	for child in get_children():
		if child is Path2D:
			var pf := child.get_node_or_null("PathFollow2D")
			if pf:
				path_follows.append(pf)


func _exit_tree() -> void:
	if timer:
		timer.stop()
	if tween and tween.is_valid():
		tween.kill()


func move_sequence() -> void:
	if path_follows.is_empty() or (path_in_time <= 0.0 and path_out_time <= 0.0):
		return

	if tween:
		tween.kill()
	tween = get_tree().create_tween().set_loops()

	tween.set_parallel(true)
	for i in path_follows.size():
		var pf := path_follows[i]
		var delay := 0.0 if extend_together else i * stagger_in_delay
		tween.tween_property(pf, "progress_ratio", 1.0, path_in_time) \
			.set_delay(delay) \
			.set_ease(in_ease_type) \
			.set_trans(in_transition)

	tween.set_parallel(false)
	tween.chain()

	tween.tween_callback(func(): if pause_at_bottom > 0.0: pause_tween())
	if pause_at_top > 0.0:
		tween.tween_interval(pause_at_top)

	tween.set_parallel(true)
	for i in path_follows.size():
		var pf := path_follows[i]
		var delay := 0.0 if retract_together else i * stagger_out_delay
		tween.tween_property(pf, "progress_ratio", 0.0, path_out_time) \
			.set_delay(delay) \
			.set_ease(out_ease_type) \
			.set_trans(out_transition)

	tween.set_parallel(false)


func pause_tween() -> void:
	tween.pause()
	timer.start(pause_at_bottom)


func _on_timer_timeout() -> void:
	tween.play()
