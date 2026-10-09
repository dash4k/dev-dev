extends Control

@onready var panel: Panel = $Panel
var player: CharacterBody2D = null

func _ready() -> void:
	panel.hide()
	player = get_tree().get_first_node_in_group("player")


func _process(_delta: float) -> void:
	if not player.is_dead:
		if Input.is_action_just_pressed("pause"):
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
