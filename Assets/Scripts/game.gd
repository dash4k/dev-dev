extends Node2D

@onready var hud_layer: CanvasLayer = $HUDLayer
@onready var hud: Control = $HUDLayer/HUD
@onready var pause_menu_layer: CanvasLayer = $PauseMenuLayer
@onready var pause_menu: Control = $PauseMenuLayer/PauseMenu
@onready var game_over_layer: CanvasLayer = $GameOverLayer
@onready var game_over: Control = $GameOverLayer/GameOver
@onready var player: CharacterBody2D = $Player
@onready var area_container: Node2D = $AreaContainer
@onready var dialogue_layer: CanvasLayer = $DialogueLayer
@onready var dialogue_box: Control = $DialogueLayer/DialogueBox
@onready var hint_box: Control = $CanvasLayer/HintBox


func _ready() -> void:
	GameManager.setup_gameplay_scene()


func show_game_over_layer() -> void:
	game_over_layer.layer += 1
	game_over.show_panel()


func hide_hud() -> void:
	hud_layer.hide()
