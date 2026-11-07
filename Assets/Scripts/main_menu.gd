extends Control

@onready var main_menu: Control = $"."
@onready var panel: Panel = $Panel


func _ready() -> void:
	EventBus.settings_hidden.connect(_on_settings_hidden)


func _on_start_game_pressed() -> void:
	var gameplay_scene := preload("res://Assets/Scenes/game.tscn")
	GameManager.toggle_new_game()
	get_tree().change_scene_to_packed(gameplay_scene)


func _on_quit_pressed() -> void:
	get_tree().quit()


func _on_settings_pressed() -> void:
	var settings := preload(Constants.SCENE_PATH.settings).instantiate()
	panel.hide()
	main_menu.add_child(settings)


func _on_settings_hidden() -> void:
	panel.show()
