extends Node

@warning_ignore("unused_signal")
signal cooldown_started(ability_name: String, duration: float)

@warning_ignore("unused_signal")
signal cooldown_finished(ability_name: String)

@warning_ignore("unused_signal")
signal start_health(health: float)

@warning_ignore("unused_signal")
signal health_change(health: float)

@warning_ignore("unused_signal")
signal camera_add_trauma(amount: float)

@warning_ignore("unused_signal")
signal start_boss_battle(max_health: float, name: String)

@warning_ignore("unused_signal")
signal boss_health_change(health: float)

@warning_ignore("unused_signal")
signal boss_death()

@warning_ignore("unused_signal")
signal dialogue_started()

@warning_ignore("unused_signal")
signal dialogue_ended()

@warning_ignore("unused_signal")
signal cutscene_walk_ended()

@warning_ignore("unused_signal")
signal cutscene_action_ended()

@warning_ignore("unused_signal")
signal settings_hidden()

@warning_ignore("unused_signal")
signal loading_start()

@warning_ignore("unused_signal")
signal loading_finished()
