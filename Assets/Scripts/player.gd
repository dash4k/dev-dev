extends CharacterBody2D

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D

const SPEED = 100.0

# Jumping variables
var jumping = false
var jumping_timer = false
var double_jump = false
var double_jump_on_cooldown = false
const JUMP_VELOCITY = -300.0
const DOUBLE_JUMP_VELOCITY_MULTIPLIER = 1.5
@onready var jump_timer: Timer = $JumpingTimers/JumpTimer
@onready var double_jump_timer: Timer = $JumpingTimers/DoubleJumpTimer
@onready var double_jump_cooldown: Timer = $JumpingTimers/DoubleJumpCooldown

# Falling variables
@onready var land_timer: Timer = $JumpingTimers/LandTimer
var in_air = false
var landing = false

# Running variables
var running = false
const RUNNING_SPEED_MULTIPLIER = 1.8

# Crouching variables
var crouching = false
const CROUCH_SPEED_MULTIPLIER = 0.5

# Rolling variables
var rolling = false
var moving_left = false
var moving_right = false
var roll_on_cooldown = false
const ROLL_SPEED_MULTIPLIER = 2.5
@onready var roll_timer: Timer = $RollingTimers/RollTimer
@onready var roll_duration: Timer = $RollingTimers/RollDuration
@onready var roll_cooldown: Timer = $RollingTimers/RollCooldown

# Climbing variables
var on_ladder = false
var side_climbing = false
var back_climbing = false
@onready var side_climb_ray_cast: RayCast2D = $SideClimbRayCast
@onready var back_climb_ray_cast: RayCast2D = $BackClimbRayCast


func _physics_process(delta: float) -> void:
	_ladder_detect()
	print("Back: ", back_climb_ray_cast.is_colliding())
	print("Side: ",side_climb_ray_cast.is_colliding())
	
	if on_ladder:
		_climbing(delta)
	else:
		_movement(delta)
	
	move_and_slide()


func _movement(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
		
	# Handle in_air
	if velocity.y > 500.0:
		in_air = true

	# Handle jump.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		jumping = true
		jumping_timer = true
		jump_timer.start(0.5)
	elif Input.is_action_just_pressed("jump") and jumping and jumping_timer and !double_jump_on_cooldown:
		velocity.y = JUMP_VELOCITY * DOUBLE_JUMP_VELOCITY_MULTIPLIER
		jumping = false
		double_jump = true
		double_jump_timer.start(0.7)
		
	# Handle run.
	if Input.is_action_just_pressed("run"):
		running = true
	if Input.is_action_just_released("run"):
		running = false
		
	# Handle roll.
	if !roll_on_cooldown:
		if Input.is_action_just_pressed("move_left"):
			if moving_left:
				_rolling()
			else:
				moving_left = true
				roll_timer.start(0.5)
		elif Input.is_action_just_pressed("move_right"):
			if moving_right:
				_rolling()
			else:
				moving_right = true
				roll_timer.start(0.5)
	
	# Handle crouch.
	crouching = true if is_on_floor() and Input.is_action_pressed("crouch") else false
	
	# Get the input direction and handle the movement/deceleration.
	var direction := Input.get_axis("move_left", "move_right")
	
	# Handle animation.
	if is_on_floor():
		if in_air:
			animated_sprite.play("land")
			in_air = false
			landing = true
			land_timer.start(0.5)
		else:
			if landing:
				pass
			elif rolling and not crouching:
				animated_sprite.play("roll")
			else:
				if direction != 0:
					if crouching:
						animated_sprite.play("crouch_walk")
					elif running:
						animated_sprite.play("run")
					else:
						animated_sprite.play("walk")
				else:
					if crouching:
						animated_sprite.play("crouch_idle")
					else:
						animated_sprite.play("idle")
	else:
		if velocity.y < 0:
			if double_jump:
				animated_sprite.play("jump_double")
			else:
				animated_sprite.play("jump")
		else:
			animated_sprite.play("fall")
	
	if direction < 0:
		animated_sprite.flip_h = true
	elif direction > 0:
		animated_sprite.flip_h = false
	
	if !landing:
		if direction:
			if crouching:
				velocity.x = direction * SPEED * CROUCH_SPEED_MULTIPLIER
			elif rolling:
				velocity.x = direction * SPEED * ROLL_SPEED_MULTIPLIER
			elif running:
				velocity.x = direction * SPEED * RUNNING_SPEED_MULTIPLIER
			else:
				velocity.x = direction * SPEED
		else:
			if rolling and not crouching:
				velocity.x = move_toward(velocity.x, 0, ROLL_SPEED_MULTIPLIER * delta)
			else:
				velocity.x = move_toward(velocity.x, 0, SPEED)
	else:
		velocity.x = 0		


func _rolling() -> void:
	rolling = true
	roll_on_cooldown = true
	roll_timer.stop()
	roll_duration.start(0.6)


func _ladder_detect() -> void:
	if side_climb_ray_cast.is_colliding() and not is_on_floor():
		if Input.is_action_pressed("jump") or Input.is_action_pressed("down"):
			on_ladder = true
			side_climbing = true
	elif back_climb_ray_cast.is_colliding() and not is_on_floor():
		if Input.is_action_pressed("jump") or Input.is_action_pressed("down"):
			on_ladder = true
			back_climbing = true
	else:
		on_ladder = false
		side_climbing = false
		back_climbing = false


func _climbing(_delta: float) -> void:
	var direction := Input.get_axis("jump", "down")
	if direction:
		velocity.y = direction * SPEED
		velocity.x = 0
		if side_climbing:
			animated_sprite.play("climb_side")
		elif back_climbing:
			animated_sprite.play("climb_back")
	else:
		animated_sprite.pause()
		velocity.y = 0
		velocity.x = 0


func _on_land_timer_timeout() -> void:
	landing = false


func _on_double_jump_timer_timeout() -> void:
	double_jump = false
	double_jump_on_cooldown = true
	double_jump_cooldown.start(2)


func _on_jump_timer_timeout() -> void:
	jumping_timer = false


func _on_double_jump_cooldown_timeout() -> void:
	double_jump_on_cooldown = false


func _on_roll_duration_timeout() -> void:
	rolling = false
	roll_cooldown.start(2)


func _on_roll_cooldown_timeout() -> void:
	roll_on_cooldown = false


func _on_roll_timer_timeout() -> void:
	moving_left = false
	moving_right = false
