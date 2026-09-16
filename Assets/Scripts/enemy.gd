extends CharacterBody2D

@export var hp_max = 100.0
@export var hp = hp_max
@export var defense = 0
@export var SPEED = 75.0
@export var knockback_strength = 200.0
@export var knockback_friction = 800.0
@export var detection_range = 150.0
@export var attack_range = 10.0
@export var hitbox_active_frames: Array[int] = []

@onready var body: CharacterBody2D = $"."
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var alerted_timer: Timer = $Timers/AlertedTimer
@onready var attack_hitboxes: Area2D = $AttackHitboxes
@onready var main_attack_hitbox: CollisionShape2D = $AttackHitboxes/MainAttackHitbox
@onready var health_bar: Control = $EnemyHealthBar

var knockback := Vector2.ZERO
var is_dead := false
var player: Node2D = null
var alerted := false
var attacking := false
var hurting := false
var hitbox_range := 0.0
var dist_to_hitbox := 0.0
var dist_to_body := 0.0

@onready var state_machine: StateMachine = $StateMachine


func _ready() -> void:
	animated_sprite.play("idle")
	player = get_tree().get_first_node_in_group("player")
	health_bar.max_health = hp_max
	health_bar.current_health = hp
	health_bar.prev_health = hp
	health_bar.visible = false


func _physics_process(delta: float) -> void:
	if is_dead:
		return

	if not is_on_floor():
		velocity += get_gravity() * delta

	if knockback.length() > 1.0:
		knockback = knockback.move_toward(Vector2.ZERO, knockback_friction * delta)
		velocity.x = knockback.x
		move_and_slide()
		return

	hitbox_range = abs(global_position.x - attack_hitboxes.global_position.x)
	_calculate_range()
	state_machine.physics_update(delta)
	move_and_slide()


func _calculate_range() -> void:
	dist_to_hitbox = attack_hitboxes.global_position.distance_to(player.global_position)
	dist_to_body = global_position.distance_to(player.global_position)


func take_damage(damage: int, source_position: Vector2 = global_position, enemy_knockback_strength: int = knockback_strength) -> void:
	if is_dead:
		return

	alert()
	hp -= damage

	health_bar.apply_damage(damage)
	if not health_bar.visible:
		health_bar.visible = true

	var direction = (global_position - source_position).normalized()
	knockback = direction * enemy_knockback_strength

	if hp <= 0:
		is_dead = true
		state_machine.call_deferred("transition_to", "death")
	else:
		state_machine.call_deferred("transition_to", "hurt")


func is_facing_player() -> bool:
	if player == null:
		return false
	var direction_to_player = sign(player.global_position.x - global_position.x)
	var facing_direction = -1 if animated_sprite.flip_h else 1
	return direction_to_player == facing_direction


func alert() -> void:
	alerted = true
	alerted_timer.start(1.5)


func death() -> void:
	queue_free()
	return


func _on_animated_sprite_2d_animation_finished() -> void:
	if animated_sprite.animation == "death":
		queue_free()
	elif animated_sprite.animation == "hurt":
		hurting = false
	elif animated_sprite.animation == "attack":
		attacking = false
		main_attack_hitbox.disabled = true


func _on_alerted_timer_timeout() -> void:
	alerted = false


func _on_attack_hitboxes_body_entered(playerBody: Node2D) -> void:
	if playerBody.is_in_group("player"):
		playerBody.take_damage(5, global_position)


func _on_animated_sprite_2d_frame_changed() -> void:
	if animated_sprite == null or animated_sprite.animation != "attack":
		return
	main_attack_hitbox.disabled = animated_sprite.frame not in hitbox_active_frames
