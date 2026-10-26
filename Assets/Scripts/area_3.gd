extends Node2D

var camera: Camera2D = null
@onready var knight: CharacterBody2D = $Knight


func _ready() -> void:
	var player = get_tree().get_first_node_in_group("player")
	camera = player.camera
	camera.limit_left = 0
	knight.process_mode = Node.PROCESS_MODE_DISABLED


func _on_dialogue_trigger_zone_body_entered(_body: Node2D) -> void:
	knight.process_mode = Node.PROCESS_MODE_INHERIT


func _on_dialogue_trigger_zone_tree_exited() -> void:
	await EventBus.dialogue_ended
	EventBus.start_boss_battle.emit(knight.hp_max, knight.boss_name)
