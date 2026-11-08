extends Node2D

@onready var cutscene_dev: CharacterBody2D = $CutsceneCharacters/CutsceneDev
@onready var cutscene_de: CharacterBody2D = $CutsceneCharacters/CutsceneDe
@onready var ending_camera: Camera2D = $EndingCamera


func _ready() -> void:
	cutscene_de.state_machine.transition_to("walk", {"direction" : 1.0, "target": 150.0})
	await EventBus.cutscene_walk_ended
	cutscene_dev.flip_character(-1.0)
	GameManager.add_dialogue("Dev", "What took you so long...?")
	GameManager.add_dialogue("MainCharacter", "Hehe... Stuff...")
	GameManager.add_dialogue("Dev", "Sure...")
	await EventBus.dialogue_ended
	cutscene_de.state_machine.transition_to("walk", {"direction" : 1.0, "target": 160.0})
	await EventBus.cutscene_walk_ended
	GameManager.add_dialogue("Dev", "...")
	await EventBus.dialogue_ended
	cutscene_de.state_machine.transition_to("giveflower")
	await EventBus.cutscene_action_ended
	cutscene_dev.state_machine.transition_to("idleflower")
	GameManager.add_dialogue("Dev", "Why...?")
	GameManager.add_dialogue("MainCharacter", "I just thought of you when I saw them...")
	GameManager.add_dialogue("Dev", "You're weird you know...")
	GameManager.add_dialogue("MainCharacter", "Maybe... or I’m just madly in love with you...")
	GameManager.add_dialogue("Dev", "...")
	GameManager.add_dialogue("Dev", "...Thanks")
	GameManager.add_dialogue("MainCharacter", "I love you too Dev... I love you much more...")
	GameManager.add_dialogue("Dev", "Shut up...")
	GameManager.add_dialogue("MainCharacter", "Hehe...")
	await EventBus.dialogue_ended
	create_tween().tween_property(ending_camera, "offset:y", 50, 5.0)
	GameManager.toggle_credit()
