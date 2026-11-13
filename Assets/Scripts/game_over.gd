extends Control

@onready var panel: Panel = $BlurPanel
var tween: Tween = null

func _ready() -> void:
	panel.hide()


func _exit_tree() -> void:
	if tween and tween.is_valid():
		tween.kill()


func show_panel() -> void:
	var mat := panel.material as ShaderMaterial
	panel.show()
	panel.modulate.a = 0.0

	tween = create_tween()
	tween.tween_property(panel, "modulate:a", 1.0, 2)
	mat.set_shader_parameter("blur_amount", 0.0)

	await tween.finished
	tween = create_tween()
	tween.tween_property(mat, "shader_parameter/blur_amount", 4.0, 3.0)


func _on_restart_pressed() -> void:
	GameManager.restart_level()


func _on_main_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://Assets/Scenes/main_menu.tscn")


func _on_quit_pressed() -> void:
	get_tree().quit()
