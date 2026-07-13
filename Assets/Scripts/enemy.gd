extends CharacterBody2D

@export var hp_max = 100.0
@export var hp = hp_max
@export var defense = 0
@export var SPEED = 75.0
@export var knockback_strength = 200.0
@export var knockback_friction = 800.0
@export var detection_range = 150.0
@export var attack_range = 10.0
@export var hitbox_active_frames: Array[int] = [7]

@onready var body: CharacterBody2D = $"."
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var alerted_timer: Timer = $Timers/AlertedTimer
@onready var attack_timer: Timer = $Timers/AttackTimer
@onready var attack_hitboxes: Area2D = $AttackHitboxes
@onready var main_attack_hitbox: CollisionShape2D = $AttackHitboxes/MainAttackHitbox

var knockback := Vector2.ZERO
var is_dead := false
var player: Node2D = null
var alerted := false
var attacking := false
var hitbox_range := 0.0

enum State { IDLE, CHASE, ATTACK }
var current_state: State = State.IDLE


func _ready() -> void:
	animated_sprite.play("idle")
	player = get_tree().get_first_node_in_group("player")
	hitbox_range = abs(global_position.x - attack_hitboxes.global_position.x)
	print(hitbox_range)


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

	_update_state()
	_run_state()
	move_and_slide()


func _take_damage(damage: int, source_position: Vector2 = global_position) -> void:
	if is_dead:
		return
	
	_alerted()
	hp -= damage
	
	var direction = (global_position - source_position).normalized()
	knockback = direction * knockback_strength
	
	if hp <= 0:
		is_dead = true
		animated_sprite.play("death")
	else:
		animated_sprite.play("hurt")


func _update_state() -> void:
	if player == null:
		current_state = State.IDLE
		return
	
	if not player.is_on_floor():
		current_state = State.IDLE
		return

	if attacking:
		return

	var dist_to_hitbox = attack_hitboxes.global_position.distance_to(player.global_position)
	var dist_to_body = global_position.distance_to(player.global_position)
	if dist_to_hitbox <= attack_range:
		current_state = State.ATTACK
	elif (dist_to_hitbox <= detection_range and not (player.crouching and not _is_facing_player())) or alerted or (dist_to_body <= hitbox_range and not alerted):
		current_state = State.CHASE
	else:
		current_state = State.IDLE


func _run_state() -> void:
	match current_state:
		State.IDLE:
			velocity.x = 0
			animated_sprite.play("idle")
		State.CHASE:
			var dx = player.global_position.x - attack_hitboxes.global_position.x
			var direction_x = sign(dx)
			velocity.x = direction_x * SPEED
			animated_sprite.play("walk")
			animated_sprite.flip_h = direction_x < 0
			if abs(dx) - hitbox_range > 2: # 2 is the min value before dead lock occurs
				attack_hitboxes.position.x = -abs(attack_hitboxes.position.x) if direction_x < 0 else abs(attack_hitboxes.position.x)
		State.ATTACK:
			if not attacking:
				if not _is_facing_player():
					animated_sprite.flip_h = !animated_sprite.flip_h
				attacking = true
				velocity.x = 0
				animated_sprite.play("attack")
				attack_timer.start(1)
				_alerted()


func _is_facing_player() -> bool:
	if player == null:
		return false
	var direction_to_player = sign(player.global_position.x - global_position.x)
	var facing_direction = -1 if animated_sprite.flip_h else 1
	return direction_to_player == facing_direction


func _alerted() -> void:
	alerted = true
	alerted_timer.start(1.5)


func _on_animated_sprite_2d_animation_finished() -> void:
	if animated_sprite.animation == "death":
		queue_free()
	elif animated_sprite.animation == "hurt":
		animated_sprite.play("idle")
	elif animated_sprite.animation == "attack":
		attacking = false
		main_attack_hitbox.disabled = true


func _on_alerted_timer_timeout() -> void:
	alerted = false


func _on_attack_timer_timeout() -> void:
	attacking = false
	main_attack_hitbox.disabled = true

func _on_attack_hitboxes_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		body._take_damage(5, global_position)


func _on_animated_sprite_2d_frame_changed() -> void:
	if animated_sprite == null or animated_sprite.animation != "attack":
		return
	main_attack_hitbox.disabled = animated_sprite.frame not in hitbox_active_frames
