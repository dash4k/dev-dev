extends State

# Player is shooting (shoot input is pressed)
var bullet_spawn := false


func enter(_msg: Dictionary = {}) -> void:
	bullet_spawn = false
	character.animated_sprite.play("pistol_shoot")
	character.velocity.x = 0.0
	character.trigger_shooting()
	character.standing_hitbox.disabled = false


func exit() -> void:
	character.standing_hitbox.disabled = true


func physics_update(_delta: float) -> void:
	if not character.shooting:
		state_machine.transition_to("pistolidle")
		return
	if character.animated_sprite.frame == 2 and not bullet_spawn:
		character.spawn_bullet()
		Utils.play_sfx(character, "PISTOL", 0.8, 1.0)
		bullet_spawn = true
