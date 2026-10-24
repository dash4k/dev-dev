extends CharacterBody2D

var interacting := false
var grabbed := false
@export var SPEED := 20.0
@onready var box: CharacterBody2D = $"."
@onready var interact_hint: Control = $InteractHint

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
		turn_off_interaction()

	move_and_slide()


func turn_on_interaction() -> void:
	interacting = true


func turn_off_interaction() -> void:
	interacting = false


func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and not grabbed:
		interact_hint.show_hint()


func _on_area_2d_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		interact_hint.hide_hint()
