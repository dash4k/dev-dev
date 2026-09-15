extends Control

var cooldown_duration := 0.0
var cooldown_time_left := 0.0
var active := false
@onready var progress_bar: TextureProgressBar = $TextureProgressBar


func _physics_process(delta: float) -> void:
	if active:
		decrease_value(delta)


func decrease_value(delta: float) -> void:
	cooldown_time_left -= delta
	if cooldown_time_left <= 0.0:
		active = false
		cooldown_time_left = 0.0
		return
	progress_bar.value = (cooldown_time_left / cooldown_duration) * 100
	return


func set_values(total_duration: float) -> void:
	cooldown_duration = total_duration
	cooldown_time_left = cooldown_duration
	active = true
	progress_bar.value = 100.0
	return
