extends Control



func _on_start_game_pressed() -> void:
	var gameplay_scene := preload("res://Assets/Scenes/game.tscn")
	GameManager.toggle_new_game()
	get_tree().change_scene_to_packed(gameplay_scene)


func _on_quit_pressed() -> void:
	get_tree().quit()
