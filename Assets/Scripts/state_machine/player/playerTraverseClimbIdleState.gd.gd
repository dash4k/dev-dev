extends State

var half_height := 0.0
var capsule: CapsuleShape2D = null
var hitbox_center_offset_y := 0.0
var player_rect: Rect2
var area_rect: Rect2
var distance_to_left := 0.0
var distance_to_right := 0.0
const MIN_GAP := 20

func enter(_msg: Dictionary = {}) -> void:
	if not character.current_traverse_area:
		state_machine.transition_to("idle")
		return
	else:
		player_rect = Utils.get_global_rectangle_rect(character.traverse_area_detector)
		area_rect = Utils.get_global_rectangle_rect(character.current_traverse_area)
		distance_to_left = abs(area_rect.position.x - player_rect.end.x)
		distance_to_right = abs(area_rect.end.x - player_rect.position.x) 

	capsule = character.standing_hitbox.shape as CapsuleShape2D
	half_height = capsule.height * 0.5
	hitbox_center_offset_y = character.standing_hitbox.position.y
	character.global_position.y = character.current_traverse_area.global_position.y + half_height - hitbox_center_offset_y

	character.animated_sprite.play("traverse_climb_idle")

	character.velocity.x = 0.0
	character.velocity.y = 0.0

	character.standing_hitbox.disabled = false


func exit() -> void:
	character.standing_hitbox.disabled = true


func physics_update(_delta: float) -> void:
	if not character.on_traverse_area:
		state_machine.transition_to("idle")
		return

	if Input.is_action_just_pressed("jump"):
		state_machine.transition_to("jump")
		return
	elif Input.is_action_just_pressed("down"):
		state_machine.transition_to("fall")
		return

	print(distance_to_left, " | ", distance_to_right)
	var direction := Input.get_axis("move_left", "move_right")
	if direction:
		if (direction > 0 and distance_to_right > MIN_GAP) or (direction < 0 and distance_to_left > MIN_GAP):
			state_machine.transition_to("traverseclimb", { "direction": direction })
			return

	character.velocity.x = 0.0
	character.velocity.y = 0.0
