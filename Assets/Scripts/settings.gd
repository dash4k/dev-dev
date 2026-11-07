extends Control

@onready var audio: VBoxContainer = $CanvasLayer/Contents/Audio
@onready var input: VBoxContainer = $CanvasLayer/Contents/Input
@onready var settings: Control = $"."

func _ready() -> void:
	settings.visible = true
	audio.visible = true
	input.visible = false


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		_exit()


func _exit() -> void:
	settings.visible = false
	queue_free()
	EventBus.settings_hidden.emit()


func _on_audio_pressed() -> void:
	audio.visible = true
	input.visible = false


func _on_input_pressed() -> void:
	audio.visible = false
	input.visible = true


func _on_back_pressed() -> void:
	_exit()
