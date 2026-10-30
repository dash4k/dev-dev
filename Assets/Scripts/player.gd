extends CharacterBody2D

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var camera: Camera2D = $Camera

const SPEED := 100.0

# Jumping variables
var jumping_timer := false
var double_jump := false
var double_jump_on_cooldown := false
var on_coyote_time := false
const JUMPING_VELOCITY := -300.0
const DOUBLE_JUMPING_VELOCITY_MULTIPLIER := 1.5
@onready var jump_timer: Timer = $JumpingTimers/JumpTimer
@onready var double_jump_timer: Timer = $JumpingTimers/DoubleJumpTimer
@onready var double_jump_cooldown: Timer = $JumpingTimers/DoubleJumpCooldown
@onready var coyote_timer: Timer = $JumpingTimers/CoyoteTimer

# Falling variables
@onready var land_timer: Timer = $JumpingTimers/LandTimer
var in_air := false
var landing := false

# Running variables
var running := false
const RUNNING_SPEED_MULTIPLIER := 1.8

# Crouching variables
var crouching := false
var disable_standing := false
const CROUCHING_SPEED_MULTIPLIER := 0.5
@onready var top_obstacle_hitbox: CollisionShape2D = $TopObstacleDetector/CollisionShape2D

# Rolling variables
var rolling := false
var moving_left := false
var moving_right := false
var roll_on_cooldown := false
var on_roll_timer := false
const ROLLING_SPEED_MULTIPLIER := 2.5
@onready var roll_timer: Timer = $RollingTimers/RollTimer
@onready var roll_duration: Timer = $RollingTimers/RollDuration
@onready var roll_cooldown: Timer = $RollingTimers/RollCooldown

# Sliding variables
var sliding_damage := 5.0
var sliding_knockback_strength := 400.0
var allow_sliding := false
var sliding := false
const SLIDING_SPEED_MULTIPLIER := 2
@onready var allow_sliding_timer: Timer = $SlidingTimers/AllowSlidingTimer
@onready var kick_hitbox: Area2D = $KickHitbox
@onready var sliding_hitbox: CollisionShape2D = $KickHitbox/SlidingHitbox

# Climbing variables
const TRAVERSE_SPEED_MULTIPLIER := 0.5
const PULL_FRAMES: Array[int] = [3, 4]
var current_ladder: Area2D = null
var current_ledge: Area2D = null
var current_traverse_area: Area2D = null
var current_ladder_top: Area2D = null
var on_ladder := false
var at_ladder_top := false
var at_ledge_top := false
var on_traverse_area := false
var ledge_climbing := false
var ledge_climbing_allow_ascending := false
var traversing := false
var ladder_detector_shape: RectangleShape2D = null
var ladder_detector_top_local_offset := 0.0
var ledge_top_shape: RectangleShape2D = null
var ledge_bottom_y := 0.0
@onready var ladder_detector_collision_shape_2d: CollisionShape2D = $LadderDetector/CollisionShape2D
@onready var footing_hitbox: Area2D = $FootingHitbox
@onready var traverse_area_detector: Area2D = $TraverseAreaDetector
@onready var ladder_detector: Area2D = $LadderDetector

# Wall sliding variables
var current_wall: Area2D = null
var on_slideable_wall := false
var wall_slide_cooldown := false
@onready var wall_detector: Area2D = $WallDetector

# Attacking variables
var attacking := false
var attack_1 := false
var attack_2 := false
@onready var sword_hitboxes: Area2D = $SwordHitboxes
@onready var sword_hitbox_1: CollisionShape2D = $SwordHitboxes/SwordHitbox_1
@onready var sword_hitbox_2: CollisionShape2D = $SwordHitboxes/SwordHitbox_2
@onready var sword_hitbox_3: CollisionShape2D = $SwordHitboxes/SwordHitbox_3
@onready var sword_hitbox_4: CollisionShape2D = $SwordHitboxes/SwordHitbox_4
@onready var sword_hitbox_5: CollisionShape2D = $SwordHitboxes/SwordHitbox_5

# Shooting variables
var shooting := false
var aiming := false
var bullet := preload(Constants.SCENE_PATH.bullet)
@onready var pistol_muzzle: Marker2D = $PistolMuzzle
@onready var pistol_timer: Timer = $PistolTimer

# Combat variables
var hp_max := 100
var hp := hp_max
var is_dead := false
var hurting := false
var knockback := Vector2.ZERO
var knockback_strength = 200.0
var knockback_friction = 800.0

# Object variables
var interacting := false
var grabbing := false
var current_box: CharacterBody2D = null
var current_flower: StaticBody2D = null
@onready var flower_detector: Area2D = $FlowerDetector
@onready var box_detector: Area2D = $BoxDetector

# Hitboxes
@onready var standing_hitbox: CollisionShape2D = $StandingHitbox
@onready var ducking_hitbox: CollisionShape2D = $DuckingHitbox
@onready var head_hitbox: CollisionShape2D = $HeadHitbox

# Reset position variables
var allow_reset_position := true
var prev_position : Vector2 = position
@onready var reset_position_cooldown: Timer = $ResetPositionTimers/ResetPositionCooldown
@onready var reset_position_timer: Timer = $ResetPositionTimers/ResetPositionTimer

# Audio
var sfx_played := false
var impact_played := false

# State Machine
@onready var state_machine: Node = $StateMachine


func _ready() -> void:
	reset_position_timer.start(5)
	ladder_detector_shape = ladder_detector_collision_shape_2d.shape
	ladder_detector_top_local_offset = ladder_detector_collision_shape_2d.position.y - ladder_detector_shape.size.y / 2
	floor_snap_length = 16.0
	floor_stop_on_slope = true
	floor_constant_speed = true
	EventBus.start_health.emit(hp_max)


func _physics_process(delta: float) -> void:
	 # Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta


	if not is_dead:
		if knockback.length() > 1.0:
			knockback = knockback.move_toward(Vector2.ZERO, knockback_friction * delta)
			velocity = knockback
			move_and_slide()
			return

		if Input.is_action_just_pressed("reset") and allow_reset_position:
			reset_player_position()
			return

	state_machine.physics_update(delta)
	move_and_slide()


func trigger_rolling() -> void:
	moving_left = false 
	moving_right = false
	rolling = true
	roll_on_cooldown = true
	roll_timer.stop()
	roll_duration.start(0.6)


func trigger_sliding() -> void:
	sliding = true


func take_damage(damage: int, source_position: Vector2 = global_position) -> void:
	if is_dead:
		return

	hp -= damage
	EventBus.health_change.emit(hp)
	EventBus.camera_add_trauma.emit(damage * 0.05)

	var direction = (global_position - source_position).normalized()
	knockback = direction * knockback_strength

	if hp <= 0:
		is_dead = true
		state_machine.call_deferred("transition_to", "death")
	else:
		state_machine.call_deferred("transition_to", "hurt")


func end_attack() -> void:
	attacking = false
	attack_1 = false
	attack_2 = false
	sword_hitbox_1.disabled = true
	sword_hitbox_2.disabled = true
	sword_hitbox_3.disabled = true
	sword_hitbox_4.disabled = true
	sword_hitbox_5.disabled = true


func change_direction(direction: float) -> void:
	if direction < 0:
		animated_sprite.flip_h = true
		sword_hitboxes.scale.x = -1
		footing_hitbox.scale.x = -1
		kick_hitbox.scale.x = -1
		wall_detector.scale.x = -1
		flower_detector.scale.x = -1
		box_detector.scale.x = -1
		traverse_area_detector.scale.x = -1
		pistol_muzzle.position.x = -abs(pistol_muzzle.position.x)
		head_hitbox.position.x = abs(head_hitbox.position.x)
	elif direction > 0:
		animated_sprite.flip_h = false
		sword_hitboxes.scale.x = 1
		footing_hitbox.scale.x = 1
		kick_hitbox.scale.x = 1
		wall_detector.scale.x = 1
		flower_detector.scale.x = 1
		box_detector.scale.x = 1
		traverse_area_detector.scale.x = 1
		pistol_muzzle.position.x = abs(pistol_muzzle.position.x)
		head_hitbox.position.x = -abs(head_hitbox.position.x)


func setup_rolling(direction: float) -> void:
		if direction != 0:
			if direction < 0:
				moving_left = true
				moving_right = false
			elif direction > 0:
				moving_left = false
				moving_right = true
			roll_timer.start(0.2)
			on_roll_timer = true


func trigger_shooting() -> void:
	shooting = true
	aiming = true
	pistol_timer.start(1.0)


func spawn_bullet() -> void:
	var bullet_instance = bullet.instantiate()
	bullet_instance.global_position = pistol_muzzle.global_position
	bullet_instance.direction = -1.0 if animated_sprite.flip_h else 1.0
	get_parent().add_child(bullet_instance)


func turn_on_interaction_box(box: CharacterBody2D) -> void:
	interacting = true
	current_box = box


func turn_off_interaction_box() -> void:
	interacting = false
	if current_box:
		current_box.turn_off_interaction()
		current_box = null


func turn_on_interaction_flower(flower: StaticBody2D) -> void:
	interacting = true
	current_flower = flower


func turn_off_interaction_flower() -> void:
	interacting = false
	current_flower = null


func teleport_to_location(new_location: Vector2) -> void:
	position = new_location
	state_machine.transition_to("land")
	await get_tree().physics_frame
	return


func teleport_to_spawn_point() -> void:
	var player_start_position = get_tree().get_first_node_in_group("player_start_position")
	position = player_start_position.position
	return


func check_one_way_ground_collision() -> bool:
	for i in get_slide_collision_count():
		var collision = get_slide_collision(i)
		var collider = collision.get_collider()

		if collider is TileMapLayer:
			var rid = collision.get_collider_rid()
			var layer = PhysicsServer2D.body_get_collision_layer(rid)
			if layer & (1 << 4):
				return true
		elif collider.has_method("get_collision_layer_value") and collider.get_collision_layer_value(5):
			return true
	return false


func reset_player_position() -> void:
	teleport_to_location(prev_position)
	allow_reset_position = false
	reset_position_cooldown.start(10)
	EventBus.cooldown_started.emit("reset_position", reset_position_cooldown.wait_time)
	return


func start_coyote_time() -> void:
	on_coyote_time = true
	coyote_timer.start(1)


func stop_coyote_time() -> void:
	on_coyote_time = false
	coyote_timer.stop()


func play_sfx(sfx_name: String, pitch_variation_start: float = 1.0, pitch_variation_end: float = 1.0) -> void:
	var stream: AudioStream = Constants.PLAYER_SFX.get(sfx_name)
	if not stream:
		return
	var p := AudioStreamPlayer2D.new()
	p.stream = stream
	p.pitch_scale = randf_range(pitch_variation_start, pitch_variation_end)
	p.bus = "SFX"
	add_child(p)
	p.finished.connect(p.queue_free)
	p.play()


func sword_clash_target() -> String:
	var hit_environment := false
	for body in sword_hitboxes.get_overlapping_bodies():
		if body == self:
			continue
		if body.is_in_group("enemies") or body.is_in_group("boss"):
			return "enemy"
		hit_environment = true
	return "environment" if hit_environment else "none"


func _on_land_timer_timeout() -> void:
	landing = false


func _on_double_jump_timer_timeout() -> void:
	double_jump = false
	double_jump_on_cooldown = true
	double_jump_cooldown.start(2)
	EventBus.cooldown_started.emit("double_jump", double_jump_cooldown.wait_time)


func _on_jump_timer_timeout() -> void:
	jumping_timer = false


func _on_double_jump_cooldown_timeout() -> void:
	double_jump_on_cooldown = false
	EventBus.cooldown_finished.emit("double_jump")


func _on_roll_duration_timeout() -> void:
	rolling = false
	roll_cooldown.start(2)
	EventBus.cooldown_started.emit("roll", roll_cooldown.wait_time)


func _on_roll_cooldown_timeout() -> void:
	roll_on_cooldown = false
	EventBus.cooldown_finished.emit("roll")


func _on_roll_timer_timeout() -> void:
	moving_left = false
	moving_right = false
	on_roll_timer = false


func _on_sword_hitboxes_body_entered(body: Node2D) -> void:
	var damage = 10.0 if attack_1 else 5.0
	var sword_knockback = 150.0 if attack_1 else 100.0
	var bonus_damage := 15.0 * GameManager.carnation + 10.0 * GameManager.tulip
	if body.is_in_group("enemies"):
		body.take_damage(damage + bonus_damage, global_position, sword_knockback)
	elif body.is_in_group("boss"):
		body.take_damage(damage + bonus_damage)


func _on_animated_sprite_2d_animation_finished() -> void:
	if animated_sprite.animation == "attack_sword_1" or animated_sprite.animation == "attack_sword_2":
		end_attack()
	elif animated_sprite.animation == "land":
		landing = false
	elif animated_sprite.animation == "hurt":
		hurting = false
	elif animated_sprite.animation == "slide":
		sliding = false
	elif animated_sprite.animation == "pistol_shoot":
		shooting = false
	elif animated_sprite.animation == "ledge_climb" or animated_sprite.animation == "ledge_grab_climb":
		ledge_climbing = false
	elif animated_sprite.animation == "flower_grab":
		grabbing = false
	elif animated_sprite.animation == "traverse_climb":
		traversing = false
	return


func _on_ladder_detector_area_entered(area: Area2D) -> void:
	if area.is_in_group("ladders"):
		current_ladder = area
		on_ladder = true
	
	if area.is_in_group("ladder_tops"):
		current_ladder_top = area
		at_ladder_top = true

	if area.is_in_group("ledge_tops"):
			current_ledge = area
			at_ledge_top = true
			var ladder_collision_shape_2d: CollisionShape2D = area.get_node("CollisionShape2D")
			ledge_top_shape = ladder_collision_shape_2d.shape
			ledge_bottom_y = ladder_collision_shape_2d.global_position.y + ledge_top_shape.size.y / 2


func _on_ladder_detector_area_exited(area: Area2D) -> void:
	if area == current_ladder:
		current_ladder = null
		on_ladder = false
	
	if area.is_in_group("ladder_tops"):
		current_ladder_top = null
		at_ladder_top = false

	if area.is_in_group("ledge_tops"):
		at_ledge_top = false


func _on_allow_sliding_timer_timeout() -> void:
	allow_sliding = true
	return


func _on_pistol_timer_timeout() -> void:
	aiming = false


func _on_footing_hitbox_area_entered(area: Area2D) -> void:
	if area.is_in_group("ledge_tops"):
		ledge_climbing_allow_ascending = false


func _on_wall_detector_area_entered(area: Area2D) -> void:
	if area.is_in_group("slide_walls"):
		current_wall = area
		on_slideable_wall = true


func _on_wall_detector_area_exited(area: Area2D) -> void:
	if area.is_in_group("slide_walls"):
		current_wall = null
		on_slideable_wall = false
		wall_slide_cooldown = false


func _on_kick_hitbox_body_entered(body: Node2D) -> void:
	if body.is_in_group("enemies"):
		body.take_damage(sliding_damage, global_position, sliding_knockback_strength)
	elif body.is_in_group("boss"):
		body.take_damage(sliding_damage)

func _on_flower_detector_body_entered(body: Node2D) -> void:
	turn_on_interaction_flower(body)


func _on_flower_detector_body_exited(_body: Node2D) -> void:
	turn_off_interaction_flower()


func _on_box_detector_body_entered(body: Node2D) -> void:
	turn_on_interaction_box(body)


func _on_box_detector_body_exited(_body: Node2D) -> void:
	turn_off_interaction_box()


func _on_reset_position_cooldown_timeout() -> void:
	allow_reset_position = true
	EventBus.cooldown_finished.emit("reset_position")


func _on_reset_position_timer_timeout() -> void:
	if is_on_floor():
		prev_position = position


func _on_coyote_timer_timeout() -> void:
	on_coyote_time = false


func _on_traverse_area_detector_area_entered(area: Area2D) -> void:
	current_traverse_area = area
	on_traverse_area = true

func _on_traverse_area_detector_area_exited(_area: Area2D) -> void:
	current_traverse_area = null
	on_traverse_area = false


func _on_animated_sprite_2d_frame_changed() -> void:
	if animated_sprite.animation in ["attack_sword_1", "attack_sword_2"]:
		var f := animated_sprite.frame
		if not f in [3, 7, 11]:
			sfx_played = false
		if not f in [4, 8, 12]:
			impact_played = false


func _on_top_obstacle_detector_body_entered(_body: Node2D) -> void:
	disable_standing = true


func _on_top_obstacle_detector_body_exited(_body: Node2D) -> void:
	disable_standing = false
