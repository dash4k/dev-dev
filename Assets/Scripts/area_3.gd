extends Node2D

var camera: Camera2D = null
@onready var knight: CharacterBody2D = $Enemies/Knight
@onready var ground_10: TileMapLayer = $TileMapLayers/Ground_10
@onready var escape_ground: TileMapLayer = $TileMapLayers/EscapeGround
@onready var back_ground_music: AudioStreamPlayer = $BackGroundMusic


func _ready() -> void:
	var player = get_tree().get_first_node_in_group("player")
	camera = player.camera
	camera.limit_left = 0
	camera.limit_right = 4480
	knight.process_mode = Node.PROCESS_MODE_DISABLED
	escape_ground.hide()
	EventBus.boss_death.connect(_on_boss_death)


func _on_dialogue_trigger_zone_body_entered(_body: Node2D) -> void:
	knight.process_mode = Node.PROCESS_MODE_INHERIT


func _on_dialogue_trigger_zone_tree_exited() -> void:
	await EventBus.dialogue_ended
	EventBus.start_boss_battle.emit(knight.hp_max, knight.boss_name)
	back_ground_music.stream = Constants.BOSS_SFX.BATTLE
	back_ground_music.play()


func _on_boss_death() -> void:
	GameManager.add_dialogue("Knight", "How...")
	GameManager.add_dialogue("Knight", "How could you...")
	GameManager.add_dialogue("Knight", "Impossible...")
	GameManager.add_dialogue("MainCharacter", "Adios...")
	await EventBus.dialogue_ended
	back_ground_music.stop()
	back_ground_music.stream = Constants.BOSS_SFX.VICTORY
	back_ground_music.play()
	ground_10.queue_free()
	escape_ground.show()
