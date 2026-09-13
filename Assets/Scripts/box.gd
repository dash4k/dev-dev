extends CharacterBody2D

var interacting := false
@export var SPEED := 20.0
@onready var box: CharacterBody2D = $"."

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
		turn_off_interaction()

	move_and_slide()


func turn_on_interaction() -> void:
	interacting = true


func turn_off_interaction() -> void:
	interacting = false
