extends State

## Enemy is attacking player: player is on the radius of enemy's attack hitbox range
@export var attack_cooldown := 0.1
var _cooldown := 0.0
var _sfx_played := false


func enter(_msg: Dictionary = {}) -> void:
	_cooldown = 0.0
	_sfx_played = false
	_start_attack()


func exit() -> void:
	character.attacking = false
	character.main_attack_hitbox.disabled = true


func physics_update(_delta: float) -> void:
	character.velocity.x = 0.0

	if character.attacking:
		_cooldown = attack_cooldown
		_try_play_sfx()
		return

	if _cooldown > 0.0:
		_cooldown -= _delta
		if not character.animated_sprite.animation == "idle":
			character.animated_sprite.play("idle")
		return

	_decide_next()


func _start_attack() -> void:
	if character.player != null:
		character.set_facing((int(signf(character.player.global_position.x - character.global_position.x))))
	character.attacking = true
	character.animated_sprite.play("attack")


func _decide_next() -> void:
	_sfx_played = false
	var aware: bool = character.can_see_player() or character.alerted
	var in_range: bool = character.attack_zone() == 0

	if character.player.is_dead:
		state_machine.transition_to("idle")
		return

	if aware and in_range:
		_start_attack()
		return
	elif character.can_see_player():
		state_machine.transition_to("chase")
		return
	else:
		state_machine.transition_to("search")
		return


func _try_play_sfx() -> void:
	if _sfx_played:
		return
	if character.animated_sprite.animation != "attack":
		return
	if character.animated_sprite.frame >= character.sfx_frame:
		_sfx_played = true
		Utils.play_sfx(character, character.type, 0.9, 1.1, "SFX", "enemy")
