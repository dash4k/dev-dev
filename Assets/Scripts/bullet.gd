extends Area2D

const SPEED := 600.00
var direction := 0.0
@onready var timer: Timer = $Timer


func _physics_process(delta: float) -> void:
	move_local_x(direction * SPEED * delta)


func _on_timer_timeout() -> void:
	queue_free()


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("enemies"):
		body.take_damage(50, global_position)
		queue_free()
	elif body.is_in_group("boss"):
		body.take_damage(45)
		queue_free()
	else:
		queue_free()
