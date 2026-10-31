extends Control

signal credits_finished

@export var scroll_speed := 40.0
@export var fast_speed := 200.0

@onready var content: VBoxContainer = $Scroll/VBoxContainer
@onready var skip_label: Label = $SkipLabel
@onready var color_rect: ColorRect = $ColorRect

var finished := false
var skipable := false
var skip_label_tween : Tween


func _ready() -> void:
	color_rect.visible = true
	color_rect.modulate.a = 0.0
	create_tween().tween_property(color_rect, "modulate:a", 1.0, 3.0)
	await get_tree().process_frame
	content.size.x = size.x
	content.position.y = size.y
	skip_label.hide()


func _process(delta: float) -> void:
	if finished:
		return

	var speed := fast_speed if Input.is_action_pressed("ui_accept") else scroll_speed
	content.position.y -= speed * delta

	if content.position.y + content.size.y < 0.0:
		_finish()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if skipable:
			_finish()


func _finish() -> void:
	if finished:
		return
	finished = true
	credits_finished.emit()
	get_tree().change_scene_to_file("res://Assets/Scenes/main_menu.tscn")


func _on_timer_timeout() -> void:
	skipable = true
	skip_label.show()
	skip_label.modulate.a = 0.0

	create_tween().tween_property(skip_label, "modulate:a", 1.0, 2.0)

	skip_label.visible_ratio = 0.80
	skip_label_tween = create_tween().set_loops()
	skip_label_tween.tween_property(skip_label, "visible_ratio", 1.0, 2.0).from(0.80)
