extends Area2D

const SPEED := 600.00
var direction := 0.0
var on_impact := false
@onready var timer: Timer = $Timer
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D


func _physics_process(delta: float) -> void:
	if not on_impact:
		move_local_x(direction * SPEED * delta)


func _on_timer_timeout() -> void:
	queue_free()


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("enemies"):
		body.take_damage(50, global_position)
		_on_impact()
	elif body.is_in_group("boss"):
		body.take_damage(45)
		_on_impact()
	else:
		_on_impact()


func _on_impact() -> void:
	on_impact = true
	animated_sprite.play("impact")
	await animated_sprite.animation_finished
	queue_free()
