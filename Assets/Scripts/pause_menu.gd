extends Control

@onready var panel: Panel = $Panel
@onready var pause_menu: Control = $"."
var player: CharacterBody2D = null
var on_settings := false
var on_loading := false


func _ready() -> void:
	panel.hide()
	player = get_tree().get_first_node_in_group("player")
	EventBus.settings_hidden.connect(_on_settings_hidden)
	EventBus.loading_start.connect(_on_loading_start)
	EventBus.loading_finished.connect(_on_loading_finished)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") and not player.is_dead and not on_settings and not on_loading:
		get_viewport().set_input_as_handled()
		toggle_panel()


func toggle_panel() -> void:
	get_tree().paused = !get_tree().paused
	panel.visible = !panel.visible


func _on_resume_pressed() -> void:
	get_tree().paused = false
	panel.hide()


func _on_quit_pressed() -> void:
	get_tree().quit()


func _on_main_menu_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://Assets/Scenes/main_menu.tscn")


func _on_settings_pressed() -> void:
	var settings := preload(Constants.SCENE_PATH.settings).instantiate()
	on_settings = true
	panel.hide()
	pause_menu.add_child(settings)


func _on_settings_hidden() -> void:
	panel.show()
	on_settings = false


func _on_loading_start() -> void:
	on_loading = true


func _on_loading_finished() -> void:
	on_loading = false
