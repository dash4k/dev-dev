extends Control

@onready var loading: Control = $"."
@onready var label: Label = $Label
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D


func _ready() -> void:
	flash_white()
	loading.visible = true
	label.visible_ratio = 0.78
	create_tween().set_loops().tween_property(label, "visible_ratio", 1.0, 2.0).from(0.78)


func exit() -> void:
	loading.modulate.a = 1.0
	var tween := create_tween()
	tween.tween_property(loading, "modulate:a", 0.0, 1.0)
	tween.tween_callback(queue_free)


func flash_white() -> void:
	var mat := animated_sprite.material as ShaderMaterial
	mat.set_shader_parameter("flash_amount", 1.0)
