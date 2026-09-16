extends Control

var max_health := 0.0
var current_health := 0.0
var prev_health := 0.0
@onready var texture_progress_bar: TextureProgressBar = $TextureProgressBar
@onready var delay_bar: TextureProgressBar = $DelayBar
@onready var delay_timer: Timer = $DelayTimer

var delay_tween : Tween


func _ready() -> void:
	texture_progress_bar.value = 100.0
	delay_bar.value = 100


func apply_damage(damage: float) -> void:
	current_health = max(current_health - damage, 0)
	set_health()


func set_health() -> void:
	texture_progress_bar.value = (current_health / max_health) * 100
	delay_timer.start(0.6)
	return


func _on_delay_timer_timeout() -> void:
	if delay_tween and delay_tween.is_running():
		delay_tween.kill()

	delay_bar.value = (prev_health / max_health) * 100

	delay_tween = create_tween()
	delay_tween.tween_property(delay_bar, "value", ((current_health / max_health) * 100), 0.4).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	prev_health = current_health
	return
