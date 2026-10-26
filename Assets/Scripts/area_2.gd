extends Node2D

var camera: Camera2D = null


func _ready() -> void:
	var player = get_tree().get_first_node_in_group("player")
	camera = player.camera
	camera.limit_right = 10600
