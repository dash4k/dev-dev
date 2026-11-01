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
@onready var hint_box: Control = $HintLayer/HintBox
@onready var credit_layer: CanvasLayer = $CreditLayer
@onready var loading_layer: CanvasLayer = $LoadingLayer


func _ready() -> void:
	GameManager.setup_gameplay_scene()


func show_game_over_layer() -> void:
	game_over_layer.layer += 1
	game_over.show_panel()


func hide_game_over_layer() -> void:
	game_over_layer.layer -= 1
	game_over.panel.hide()


func hide_hud() -> void:
	hud_layer.hide()


func show_hud() -> void:
	hud_layer.show()


func hide_hint() -> void:
	hint_box.panel.hide()
	hint_box.empty_hint()


func show_credit_layer() -> void:
	credit_layer.layer += 2
	var credits = preload(Constants.SCENE_PATH.credit).instantiate()
	credit_layer.add_child(credits)


func show_loading_layer() -> void:
	loading_layer.layer += 2
	var loading = preload(Constants.SCENE_PATH.loading).instantiate()
	loading_layer.add_child(loading)


func hide_loading_layer() -> void:
	var loading = loading_layer.get_child(0)
	loading.exit()
	loading_layer.layer -= 2
