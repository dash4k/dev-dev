extends Control

const CHAR_READ_RATE := 0.01
var active: bool = false
var tween: Tween
var fade_tween: Tween

@onready var hint_box: Control = $"."
@onready var panel: Panel = $Panel
@onready var text: RichTextLabel = $Panel/Text
@onready var timer: Timer = $Timer

enum State {
	READY,
	READING,
	FINISHED
}

var current_state := State.READY
var hints: Array[String] = []

func _ready() -> void:
	panel.visible = false
	EventBus.dialogue_started.connect(_on_dialogue_started)
	EventBus.dialogue_ended.connect(_on_dialogue_ended)


func _process(_delta: float) -> void:
	if current_state == State.READY and active and !hints.is_empty():
		display_hint()


func hide_hint() -> void:
	panel.visible = true
	_fade(0.0, 2.0)


func add_hint(new_hint: String) -> void:
	hints.push_back(new_hint)


func display_hint() -> void:
	change_state(State.READING)
	panel.visible = true
	_fade(1.0, 1.0)
	var new_dialogue_to_show = hints.pop_front()
	text.text = new_dialogue_to_show
	text.visible_ratio = 0.0
	if tween:
		tween.kill()
	tween = create_tween()
	tween.tween_property(text, "visible_ratio", 1.0, len(new_dialogue_to_show) * CHAR_READ_RATE).set_trans(Tween.TRANS_LINEAR).set_ease(Tween.EASE_IN)
	await tween.finished
	change_state(State.FINISHED)
	timer.start(1.8)


func change_state(new_state) -> void:
	current_state = new_state


func _on_dialogue_started() -> void:
	active = false


func _on_dialogue_ended() -> void:
	active = true


func _on_timer_timeout() -> void:
	if current_state != State.FINISHED:
		return
	if hints.is_empty():
		hide_hint()
	change_state(State.READY)


func _fade(to: float, duration: float) -> void:
	if fade_tween:
		fade_tween.kill()
	fade_tween = create_tween()
	fade_tween.tween_property(panel, "modulate:a", to, duration)


func empty_hint() -> void:
	hints = []
