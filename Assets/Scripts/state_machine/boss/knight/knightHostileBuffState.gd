extends State

var hp_boost := 50.0


func enter(_msg: Dictionary = {}) -> void:
	character.animated_sprite.play("hostile_buff")
	await character.animated_sprite.animation_finished
	character.hp += hp_boost
	character.buffed = true
	EventBus.boss_health_change.emit(character.hp)
	character.buff_timer.start(5)
	character.buff_cooldown.start(10)
	state_machine.transition_to("hostileidle")
	Utils.play_sfx(character, "DRINKING", 0.9, 1.1, "SFX_BOSS", "boss")
