extends Node

const MIN_LOADING_TIME: float = 0.5
var starting_area := 1
var current_area := 1
var ending_area := 4

var reloading := false
var game_over := false

var max_carnation := 14
var max_tulip := 10
var prev_carnation := 0
var prev_tulip := 0
var carnation := 0
var tulip := 0

var game: Node2D = null
var new_game := false


func setup_gameplay_scene() -> void:
	if game_over:
		game_over = false
	if new_game:
		current_area = starting_area
		carnation = 0
		tulip = 0
		prev_carnation = 0
		prev_tulip = 0
	game = get_tree().get_first_node_in_group("game")
	game.hud.initialize_flowers_count()

	if game.area_container and game.player and game.hud:
		load_area(current_area)


func next_level() -> void:
	current_area += 1
	prev_carnation = carnation
	prev_tulip = tulip
	load_area(current_area)


func load_area(area_number: int) -> void:
	if not game.area_container or not game.player or not game.hud:
		return
	reloading = true
	EventBus.loading_start.emit()
	game.player.process_mode = Node.PROCESS_MODE_DISABLED
	game.show_loading_layer()
	game.hide_hint()

	var start_time := Time.get_ticks_msec()

	var scene: PackedScene = load(Constants.SCENE_PATH["area" + str(area_number)]) as PackedScene
	if !scene:
		return

	Utils.finish_timer(game.player)
	await Utils.fade_bus("Master", -80.0)

	for child in game.area_container.get_children():
		child.queue_free()
		await child.tree_exited

	var instance := scene.instantiate()
	game.area_container.add_child(instance)


	var elapsed := (Time.get_ticks_msec() - start_time) / 1000.0
	if elapsed < MIN_LOADING_TIME:
		await get_tree().create_timer(MIN_LOADING_TIME - elapsed).timeout

	game.player.process_mode = Node.PROCESS_MODE_INHERIT
	game.player.reset_position_timer.start(5)
	game.player.teleport_to_spawn_point()
	reloading = false
	
	if current_area == ending_area:
		game.player.process_mode = Node.PROCESS_MODE_DISABLED
		game.player.visible = false
		game.player.camera.enabled = false
		var end_cam := instance.get_node("EndingCamera") as Camera2D
		end_cam.make_current()
		game.hide_hud()

	if current_area != 2:
		game.player.point_light.enabled = false
	else:
		game.player.point_light.enabled = true

	game.hide_loading_layer()
	game.show()
	Utils.fade_bus("Master", 0.0)


func toggle_game_over() -> void:
	game.show_game_over_layer()
	game.hide_hud()
	game.hide_hint()
	var bgm := game.get_tree().get_first_node_in_group("background_music") as AudioStreamPlayer
	bgm.stream = Constants.PLAYER_SFX.DEATH
	bgm.play()


func add_dialogues(zone: Area2D, dialogues: Array[DialogueLine]) -> void:
	var contain_hint := false
	for dialogue in dialogues:
		if dialogue.name == "System":
			game.hint_box.add_hint(dialogue.text)
			contain_hint = true
		else:
			game.dialogue_box.add_dialogue(dialogue.name, dialogue.text)
	if game.dialogue_box.dialogue_empty() and contain_hint:
		game.hint_box.active = true
	else:
		game.hint_box.active = false
	zone.queue_free()


func add_dialogue(character_name: String, dialogue: String) -> void:
	game.dialogue_box.add_dialogue(character_name, dialogue)


func active_dialogue() -> bool:
	return game.dialogue_box.active


func add_flower(flower: String) -> void:
	match flower.to_lower():
		"carnation":
			carnation += 1
		"tulip":
			tulip += 1
		_:
			return
	game.hud.update_flowers_count(flower)


func restart_level() -> void:
	carnation = prev_carnation
	tulip = prev_tulip
	game.hide_game_over_layer()
	game.show_hud()
	game.hide_hint()
	game.dialogue_box.empty_dialogue()
	new_game = false
	game.get_tree().reload_current_scene()


func toggle_new_game() -> void:
	new_game = true


func toggle_credit() -> void:
	game.show_credit_layer()
