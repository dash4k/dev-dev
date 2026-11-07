extends CharacterBody2D

@export_enum("rat", "slime") var type: String = "rat"
@export var hp_max := 100.0
@export var hp := hp_max
@export var defense := 0
@export var SPEED := 75.0
@export var knockback_strength := 200.0
@export var knockback_friction := 800.0
@export var detection_range := 150.0
@export var attack_range := 10.0
@export var hitbox_active_frames: Array[int] = []
@export var PATROL_SPEED := 40.0
@export var sight_range := 300.0
@export var fov_degrees := 120.0
@export var eye_offset: Vector2 = Vector2(0, -8)
@export var awareness_radius := 50.0
@export var attack_vertical_tolerance := 30.0
@export var sfx_frame := 0

@onready var body: CharacterBody2D = $"."
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var alerted_timer: Timer = $Timers/AlertedTimer
@onready var attack_hitboxes: Area2D = $AttackHitboxes
@onready var main_attack_hitbox: CollisionShape2D = $AttackHitboxes/MainAttackHitbox
@onready var health_bar: Control = $EnemyHealthBar
@onready var ledge_check: RayCast2D = $LedgeCheck
@export var player_half_width := 6.0

var knockback := Vector2.ZERO
var is_dead := false
var player: Node2D = null
var alerted := false
var attacking := false
var hurting := false
var hitbox_range := 0.0
var dist_to_body := 0.0
var facing := 1
var last_known_position: Vector2
var _base_collision_x := 0.0
var _base_ledge_x := 0.0
var _base_hitboxes_x := 0.0
var _base_main_hitbox_x := 0.0

@onready var state_machine: StateMachine = $StateMachine


func _ready() -> void:
	animated_sprite.play("idle")
	player = get_tree().get_first_node_in_group("player")
	health_bar.max_health = hp_max
	health_bar.current_health = hp
	health_bar.prev_health = hp
	health_bar.visible = false
	_base_collision_x = collision_shape.position.x
	_base_ledge_x = absf(ledge_check.position.x)
	_base_hitboxes_x = attack_hitboxes.position.x
	_base_main_hitbox_x = main_attack_hitbox.position.x
	set_facing(facing)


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


func attack_zone() -> int:
	if player == null:
		return 1

	var dy := absf(player.global_position.y - main_attack_hitbox.global_position.y)
	if dy > attack_vertical_tolerance:
		return 1

	var half := 0.0
	var shape := main_attack_hitbox.shape
	if shape is RectangleShape2D:
		half = shape.size.x * 0.5
	elif shape is CircleShape2D:
		half = shape.radius

	var player_fx := (player.global_position.x - global_position.x) * facing
	var hitbox_fx := (main_attack_hitbox.global_position.x - global_position.x) * facing
	var near_edge := hitbox_fx - half - player_half_width
	var far_edge := hitbox_fx + half + player_half_width

	if player_fx < near_edge:
		return -1
	if player_fx > far_edge:
		return 1
	return 0


func would_fall_or_hit_wall(dir: int) -> bool:
	if dir == 0:
		return false
	ledge_check.position.x = _base_ledge_x * dir
	ledge_check.force_raycast_update()
	var no_floor := is_on_floor() and not ledge_check.is_colliding()
	var wall := is_on_wall() and signf(get_wall_normal().x) == -dir
	return no_floor or wall


func set_facing(direction: int) -> void:
	if direction == 0:
		return
	facing = signi(direction)
	animated_sprite.flip_h = facing < 0
	collision_shape.position.x = _base_collision_x * facing
	ledge_check.position.x = _base_ledge_x * facing
	attack_hitboxes.position.x = _base_hitboxes_x * facing
	main_attack_hitbox.position.x = _base_main_hitbox_x * facing


func at_ledge_or_wall() -> bool:
	ledge_check.force_raycast_update()
	return is_on_wall() or (is_on_floor() and not ledge_check.is_colliding())


func can_see_player() -> bool:
	if player == null:
		return false

	var eye_pos := global_position + eye_offset
	var target_pos := player.global_position
	var to_player := target_pos - eye_pos

	if to_player.length() > sight_range:
		return false

	if not alerted and to_player.length() > awareness_radius:
		var angle := rad_to_deg(Vector2(facing, 0).angle_to(to_player))
		if absf(angle) > fov_degrees * 0.5:
			return false

	var query := PhysicsRayQueryParameters2D.create(eye_pos, target_pos)
	query.collision_mask = 1 | 2 | 3
	query.exclude = [get_rid()]
	var hit := get_world_2d().direct_space_state.intersect_ray(query)

	return not hit.is_empty() and hit.collider == player


func take_damage(damage: float, source_position: Vector2 = global_position, enemy_knockback_strength: float = knockback_strength) -> void:
	if is_dead:
		return

	alert()
	last_known_position = source_position
	set_facing(int(signf(source_position.x - global_position.x)))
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
	return signi(int(player.global_position.x - global_position.x)) == facing


func alert() -> void:
	alerted = true
	alerted_timer.start(1.5)


func death() -> void:
	queue_free()
	return


func _calculate_range() -> void:
	if player == null:
		return
	dist_to_body = global_position.distance_to(player.global_position)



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
