extends Node

var starting_area := 1
var current_area := 1
var area_path := "res://Assets/Scenes/Areas/"

var reloading := false

var max_carnation := 14
var max_tulip := 10
var max_rose := 26
var carnation := 0
var tulip := 0
var rose := 0

var area_container: Node2D = null
var player: Node2D = null
var hud: Control = null


func setup_gameplay_scene() -> void:
	current_area = starting_area
	hud = get_tree().get_first_node_in_group("hud")
	player = get_tree().get_first_node_in_group("player")
	area_container = get_tree().get_first_node_in_group("area_container")

	if area_container and player and hud:
		load_area(starting_area)


func next_level() -> void:
	current_area += 1
	load_area(current_area)


func load_area(area_number: int) -> void:
	if not area_container or not player or not hud:
		return
	reloading = true

	var full_path: String = area_path + "area_" + str(area_number) + ".tscn"
	var scene: PackedScene = load(full_path) as PackedScene
	if !scene:
		return

	for child in area_container.get_children():
		child.queue_free()
		await child.tree_exited

	var instance := scene.instantiate()
	area_container.add_child(instance)

	player.teleport_to_spawn_point()
	reloading = false
