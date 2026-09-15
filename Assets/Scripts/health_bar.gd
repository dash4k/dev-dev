extends Control

var max_health := 0.0
var current_health := 0.0
@onready var texture_progress_bar: TextureProgressBar = $TextureProgressBar


func set_initial_health(health: float) -> void:
	max_health = health
	current_health = max_health
	texture_progress_bar.value = 83
	return


func update_health(health: float) -> void:
	current_health = health
	print((current_health / max_health) * 83)
	texture_progress_bar.value = (current_health / max_health) * 83
	return
