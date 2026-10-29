extends CharacterBody2D

const FACING_DEADZONE := 12.0

var player: CharacterBody2D = null

var boss_name := "Wong Ireng"
var hp_max := 800.0
var hp := hp_max
var hp_potion_strenght := 50.0
var SPEED := 150.0
var direction := 1.0
var attacking := false
var dead := false
var verticalTolerance := 0.0
var buffed := false

@onready var knight: CharacterBody2D = $"."
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D
@onready var light_attack_hitboxes: Area2D = $LightAttackHitboxes
@onready var heavy_attack_hitboxes: Area2D = $HeavyAttackHitboxes
@onready var attack_range: Area2D = $AttackRange
@onready var state_machine: StateMachine = $StateMachine
@onready var buff_timer: Timer = $Timers/BuffTimer
@onready var buff_cooldown: Timer = $Timers/BuffCooldown

@onready var _flip_nodes: Array[Node2D] = [
	light_attack_hitboxes,
	heavy_attack_hitboxes,
	attack_range,
]

var light_attack_collisions: Array[CollisionPolygon2D] = []
var heavy_attack_collisions: Array[CollisionPolygon2D] = []
var player_in_attack_range := false

var _body_shape_offset_x := 0.0

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player")
	for child in light_attack_hitboxes.get_children():
		if child is CollisionPolygon2D:
			light_attack_collisions.append(child)
	for child in heavy_attack_hitboxes.get_children():
		if child is CollisionPolygon2D:
			heavy_attack_collisions.append(child)
	verticalTolerance = get_vertical_tolerance()
	_body_shape_offset_x = absf(collision_shape_2d.position.x)


func _physics_process(delta: float) -> void:
	if dead:
		return

	if not is_on_floor():
		velocity += get_gravity() * delta

	state_machine.physics_update(delta)
	move_and_slide()


func player_approachable() -> bool:
	var dy = collision_shape_2d.global_position.y - player.global_position.y
	return absf(dy) < verticalTolerance


func facing_player() -> bool:
	if player == null:
		return false
	var dx := player.global_position.x - global_position.x
	if absf(dx) < FACING_DEADZONE:
		return true
	return signf(dx) == signf(direction)


func get_vertical_tolerance() -> float:
	var knight_capsule = collision_shape_2d.shape as CapsuleShape2D
	var knight_half_h = knight_capsule.height * 0.5 * abs(collision_shape_2d.global_scale.y)
	var player_capsule := player.standing_hitbox.shape as CapsuleShape2D
	var player_half_h = player_capsule.height * 0.5 * abs(player.standing_hitbox.global_scale.y)

	return knight_half_h + player_half_h


func flip_direction() -> void:
	direction = -direction
	_apply_facing()


func angered() -> bool:
	return hp < hp_max / 2.0


func take_damage(damage: float) -> void:
	if dead:
		return

	hp -= damage
	EventBus.boss_health_change.emit(hp)
	if hp <= 0.0:
		dead = true
		EventBus.boss_death.emit()
		state_machine.initial_state = state_machine.states["dying"]
		state_machine.call_deferred("transition_to", "dying")
	return


func _apply_facing() -> void:
	if is_zero_approx(direction):
		return
	var facing := signf(direction)
	animated_sprite.flip_h = facing < 0.0
	collision_shape_2d.position.x = _body_shape_offset_x * -facing
	for node in _flip_nodes:
		node.scale.x = facing


func _on_light_attack_hitboxes_body_entered(body: Node2D) -> void:
	var damage = 35 if buffed else 20
	if body.is_in_group("player"):
		body.take_damage(damage, global_position)


func _on_heavy_attack_hitboxes_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.take_damage(40, global_position)


func _on_attack_range_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_in_attack_range = !player.is_dead


func _on_attack_range_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_in_attack_range = false


func _on_buff_timer_timeout() -> void:
	buffed = false
