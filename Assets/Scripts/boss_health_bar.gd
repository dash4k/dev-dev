extends Control

var max_health := 0.0
var current_health := 0.0
var prev_health := 0.0
@onready var texture_progress_bar: TextureProgressBar = $Panel/TextureProgressBar
@onready var label: Label = $Label
@onready var delay_bar: TextureProgressBar = $Panel/DelayBar
@onready var delay_timer: Timer = $DelayTimer

var delay_tween: Tween


func set_label(boss_name: String) -> void:
	label.text = boss_name


func set_initial_health(health: float) -> void:
	max_health = health
	current_health = max_health
	prev_health = current_health
	texture_progress_bar.value = 100
	return


func update_health(health: float) -> void:
	current_health = health
	if delay_tween and delay_tween.is_running():
		delay_tween.kill()
	delay_tween = create_tween()
	delay_tween.tween_property(texture_progress_bar, "value", ((current_health / max_health) * 100), 0.2).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	delay_timer.start(1.0)
	return


func _on_delay_timer_timeout() -> void:
	if delay_tween and delay_tween.is_running():
		delay_tween.kill()

	delay_bar.value = (prev_health / max_health) * 100

	delay_tween = create_tween()
	delay_tween.tween_property(delay_bar, "value", ((current_health / max_health) * 100), 0.6).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	prev_health = current_health
	return
