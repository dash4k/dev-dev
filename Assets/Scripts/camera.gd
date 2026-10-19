extends Camera2D

@onready var camera: Camera2D = $"."
@export var max_shake: float = 24.0
@export var trauma_decay: float = 2.0

var player: CharacterBody2D
var default_position: Vector2
var _trauma: float = 0.0


func _physics_process(delta: float) -> void:
	_camera_ahead(delta)


func _ready() -> void:
	player = get_tree().get_first_node_in_group("player")
	default_position = camera.position
	EventBus.camera_add_trauma.connect(_add_trauma)


func _add_trauma(amount: float) -> void:
	if amount <= 0.0:
		return

	_trauma = clampf(_trauma + amount, 0.0, 1.0)


func _process(delta: float) -> void:
	_trauma = maxf(_trauma - trauma_decay * delta, 0.0)

	if _trauma == 0.0:
		offset = Vector2.ZERO
		return
	var random_offset: Vector2 = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0))
	offset = random_offset * _trauma * max_shake


func _camera_ahead(delta: float) -> void:
	var direction := Input.get_axis("move_left", "move_right")
	var target := default_position
	if Input.is_action_pressed("run") and direction != 0 and player.ducking_hitbox.disabled:
		var distance := 100 if direction < 0 else 100
		target.x += distance * direction
	if target != default_position:
		camera.position = camera.position.lerp(target, 1 * delta)
	else:
		camera.position = camera.position.lerp(target, 4 * delta)
