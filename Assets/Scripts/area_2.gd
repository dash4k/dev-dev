extends Node2D

var camera: Camera2D = null
@onready var back_ground_music: AudioStreamPlayer = $BackGroundMusic


func _ready() -> void:
	var player = get_tree().get_first_node_in_group("player")
	camera = player.camera
	camera.limit_right = 10600
	back_ground_music.autoplay = false
	back_ground_music.stop()


func _on_timer_timeout() -> void:
	back_ground_music.play()
	back_ground_music.autoplay = true
