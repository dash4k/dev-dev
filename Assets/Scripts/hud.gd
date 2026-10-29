extends Control

@onready var jumping_cooldown_progress_bar: Control = $CooldownProgressBar/HBoxContainer/JumpingCooldownProgressBar
@onready var rolling_cooldown_progress_bar: Control = $CooldownProgressBar/HBoxContainer/RollingCooldownProgressBar
@onready var reset_position_cooldown_progress_bar: Control = $CooldownProgressBar/HBoxContainer/ResetPositionCooldownProgressBar
@onready var cooldowns_container: HBoxContainer = $CooldownProgressBar/HBoxContainer
@onready var health_bar: Control = $StatusBar/VBoxContainer/HealthBar
@onready var health_bar_timer: Timer = $Timers/HealthBarTimer
@onready var fps_label: RichTextLabel = $FPS/FPSLabel
@onready var boss_health_bar: Control = $BossHealthBar
@onready var carnations_count: Label = $FlowersCounter/VBoxContainer/HBoxContainer/CarnationsCount
@onready var tulips_count: Label = $FlowersCounter/VBoxContainer/HBoxContainer2/TulipsCount

var cooldown_bars: Dictionary = {}

var fade_duration := 0.3
var active_tweens: Dictionary = {}

func _ready() -> void:
	cooldown_bars = {
		"double_jump": jumping_cooldown_progress_bar,
		"roll": rolling_cooldown_progress_bar,
		"reset_position": reset_position_cooldown_progress_bar
	}

	for bar in cooldown_bars.values():
		bar.visible = false

	boss_health_bar.visible = false

	EventBus.cooldown_started.connect(_on_cooldown_started)
	EventBus.cooldown_finished.connect(_on_cooldown_finished)
	EventBus.start_health.connect(_on_start_health)
	EventBus.health_change.connect(_on_health_change)
	EventBus.start_boss_battle.connect(_on_start_boss_battle)
	EventBus.boss_health_change.connect(_on_boss_health_change)
	EventBus.boss_death.connect(_on_boss_death)


func _physics_process(_delta: float) -> void:
	fps_label.text = "%d" % Engine.get_frames_per_second()


func _on_cooldown_started(ability_name, duration) -> void:
	show_cooldown_bar(ability_name, duration)
	return


func _on_cooldown_finished(ability_name) -> void:
	hide_cooldown_bar(ability_name)
	return


func show_cooldown_bar(ability_name: String, duration: float) -> void:
	var bar = cooldown_bars.get(ability_name)

	if !bar:
		return

	if active_tweens.has(ability_name) and active_tweens[ability_name].is_valid():
		active_tweens[ability_name].kill()

	cooldowns_container.move_child(bar, 0)
	bar.visible = true
	bar.modulate.a = 0.0

	var tween = create_tween()
	tween.tween_property(bar, "modulate:a", 1.0, fade_duration)
	active_tweens[ability_name] = tween

	if bar.has_method("set_values"):
		bar.set_values(duration)

	return


func hide_cooldown_bar(ability_name: String) -> void:
	var bar = cooldown_bars.get(ability_name)

	if !bar:
		return

	if active_tweens.has(ability_name) and active_tweens[ability_name].is_valid():
		active_tweens[ability_name].kill()

	var tween = create_tween()
	tween.tween_property(bar, "modulate:a", 0.0, fade_duration)
	tween.tween_callback(func(): bar.visible = false)
	active_tweens[ability_name] = tween
	return


func _on_start_health(health: float) -> void:
	health_bar.set_initial_health(health)
	health_bar.visible = false
	return


func _on_health_change(health: float) -> void:
	health_bar.update_health(health)
	if health_bar.visible:
		health_bar_timer.start(3)
		return
	show_health_bar()
	return


func show_health_bar() -> void:
	if active_tweens.has("health_bar") and active_tweens["health_bar"].is_valid():
		active_tweens["health_bar"].kill()

	health_bar.visible = true
	health_bar.modulate.a = 0.0

	var tween = create_tween()
	tween.tween_property(health_bar, "modulate:a", 1.0, fade_duration)
	active_tweens["health_bar"] = tween

	health_bar_timer.start(3)
	return


func hide_health_bar() -> void:
	if active_tweens.has("health_bar") and active_tweens["health_bar"].is_valid():
		active_tweens["health_bar"].kill()

	var tween = create_tween()
	tween.tween_property(health_bar, "modulate:a", 0.0, fade_duration)
	tween.tween_callback(func(): health_bar.visible = false)
	active_tweens["health_bar"] = tween
	return


func _on_health_bar_timer_timeout() -> void:
	hide_health_bar()


func _on_start_boss_battle(max_health: float, boss_name: String) -> void:
	boss_health_bar.set_initial_health(max_health)
	boss_health_bar.set_label(boss_name)
	boss_health_bar.modulate.a = 0.0
	boss_health_bar.visible = true
	create_tween().tween_property(boss_health_bar, "modulate:a", 1.0, 1.0).set_trans(Tween.TRANS_LINEAR).set_ease(Tween.EASE_IN)


func _on_boss_health_change(health: float) -> void:
	boss_health_bar.update_health(health)


func _on_boss_death() -> void:
	boss_health_bar.visible = false


func initialize_flowers_count() -> void:
	carnations_count.text = str(GameManager.carnation) + "/" + str(GameManager.max_carnation)
	tulips_count.text = str(GameManager.tulip) + "/" + str(GameManager.max_tulip)


func update_flowers_count(flower: String) -> void:
	match flower.to_lower():
		"carnation":
			carnations_count.text = str(GameManager.carnation) + "/" + str(GameManager.max_carnation)
		"tulip":
			tulips_count.text = str(GameManager.tulip) + "/" + str(GameManager.max_tulip)
		_:
			return
