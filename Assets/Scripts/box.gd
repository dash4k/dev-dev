extends CharacterBody2D

var interacting := false
@export var SPEED := 20.0
@onready var box: CharacterBody2D = $"."

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

	if interacting:
		_movement()
	else:
		velocity.x = 0.0
	move_and_slide()


func _movement() -> void:
	var direction = Input.get_axis("move_left", "move_right")
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = 0.0


func _on_player_detect_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.turn_on_interaction(box)


func _on_player_detect_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.turn_off_interaction()


func turn_on_interaction() -> void:
	interacting = true


func turn_off_interaction() -> void:
	interacting = false
