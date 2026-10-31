extends Node2D

@onready var back_ground_music: AudioStreamPlayer = $BackGroundMusic


func _ready() -> void:
	back_ground_music.stop()
	EventBus.dialogue_ended.connect(_on_dialogue_ended)


func _on_dialogue_ended() -> void:
	back_ground_music.autoplay = true
	back_ground_music.play()
