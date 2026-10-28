extends Node

var starting_area := 1
var current_area := 1
var area_path := "res://Assets/Scenes/Areas/"

var reloading := false
var game_over := false

var max_carnation := 14
var max_tulip := 10
var carnation := 0
var tulip := 0

var game: Node2D = null


func setup_gameplay_scene() -> void:
	if game_over:
		game_over = false
	current_area = starting_area
	game = get_tree().get_first_node_in_group("game")

	if game.area_container and game.player and game.hud:
		load_area(starting_area)


func next_level() -> void:
	current_area += 1
	load_area(current_area)


func load_area(area_number: int) -> void:
	if not game.area_container or not game.player or not game.hud:
		return
	reloading = true

	var full_path: String = area_path + "area_" + str(area_number) + ".tscn"
	var scene: PackedScene = load(full_path) as PackedScene
	if !scene:
		return

	for child in game.area_container.get_children():
		child.queue_free()
		await child.tree_exited

	var instance := scene.instantiate()
	game.area_container.add_child(instance)

	game.player.teleport_to_spawn_point()
	reloading = false


func toggle_game_over() -> void:
	game.show_game_over_layer()
	game.hide_hud()


func add_dialogues(zone: Area2D, dialogues: Array[DialogueLine]) -> void:
	for dialogue in dialogues:
		if dialogue.name == "System":
			game.hint_box.add_hint(dialogue.text)
		else:
			game.dialogue_box.add_dialogue(dialogue.name, dialogue.text)
	zone.queue_free()


func active_dialogue() -> bool:
	return game.dialogue_box.active
