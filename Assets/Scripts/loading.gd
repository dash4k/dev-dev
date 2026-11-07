extends Control

@onready var loading: Control = $"."
@onready var label: Label = $Label
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D


func _ready() -> void:
	loading.visible = true
	label.visible_ratio = 0.78
	create_tween().set_loops().tween_property(label, "visible_ratio", 1.0, 2.0).from(0.78)


func exit() -> void:
	loading.modulate.a = 1.0
	var tween := create_tween()
	tween.tween_property(loading, "modulate:a", 0.0, 1.0)
	tween.tween_callback(exit_callback)


func exit_callback() -> void:
	EventBus.loading_finished.emit()
	queue_free()
