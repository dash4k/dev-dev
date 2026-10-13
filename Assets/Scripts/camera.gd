extends Camera2D

@export var max_shake: float = 24.0
@export var trauma_decay: float = 2.0

var _trauma: float = 0.0


func _ready() -> void:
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
