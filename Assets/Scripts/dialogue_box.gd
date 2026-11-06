extends Control

const CHAR_READ_RATE := 0.05
var active: bool = false
var on_hold: bool = false
var tween: Tween

@onready var dialogue_panel: Panel = $DialoguePanel
@onready var text: RichTextLabel = $DialoguePanel/HBoxContainer/Panel/Text
@onready var character_name: Label = $DialoguePanel/HBoxContainer/Panel/CharacterName
@onready var end: Label = $DialoguePanel/HBoxContainer/Panel/End
@onready var main_character_icon: AnimatedSprite2D = $DialoguePanel/HBoxContainer/Panel2/MainCharacterIcon
@onready var knight_icon: AnimatedSprite2D = $DialoguePanel/HBoxContainer/Panel2/KnightIcon
@onready var dev_icon: AnimatedSprite2D = $DialoguePanel/HBoxContainer/Panel2/DevIcon

enum State {
	READY,
	READING,
	FINISHED
}

var current_state := State.READY
var dialogues: Array[Dictionary] = []

func _ready() -> void:
	hide_dialogue()


func _process(_delta: float) -> void:
	match current_state:
		State.READY:
			if !dialogues.is_empty():
				display_dialogue()
				return
		State.READING:
			if Input.is_action_just_pressed("accept"):
				if tween:
					tween.kill()
				text.visible_ratio = 1.0
				change_state(State.FINISHED)
				return
		State.FINISHED:
			if !on_hold:
				toggle_end_text()
				on_hold = true
			if Input.is_action_just_pressed("accept"):
				if dialogues.is_empty():
					hide_dialogue()
					EventBus.dialogue_ended.emit()
				change_state(State.READY)
				return


func hide_dialogue() -> void:
	text.text = ""
	character_name.text = ""
	end.text = ""
	dialogue_panel.hide()
	active = false


func match_dialogue(character: String) -> void:
	match character:
		"Dev":
			dev_icon.visible = true
			main_character_icon.visible = false
			knight_icon.visible = false
			character_name.text = "Dev"
		"MainCharacter":
			dev_icon.visible = false
			main_character_icon.visible = true
			knight_icon.visible = false
			character_name.text = "De"
		"Knight":
			dev_icon.visible = false
			main_character_icon.visible = false
			knight_icon.visible = true
			character_name.text = "Wong Ireng"
		_:
			dev_icon.visible = false
			main_character_icon.visible = false
			knight_icon.visible = false
			character_name.text = ""


func add_dialogue(new_name: String, new_text: String) -> void:
	dialogues.push_back({"name": new_name, "text": new_text})


func display_dialogue() -> void:
	EventBus.dialogue_started.emit()
	active = true
	on_hold = false
	var new_dialogue_to_show = dialogues.pop_front()
	var new_name = new_dialogue_to_show["name"]
	var new_text = new_dialogue_to_show["text"]
	change_state(State.READING)
	match_dialogue(new_name)
	end.text = ""
	text.text = new_text
	text.visible_ratio = 0.0
	dialogue_panel.show()
	if tween:
		tween.kill()
	tween = create_tween()
	tween.tween_property(text, "visible_ratio", 1.0, len(new_text) * CHAR_READ_RATE).set_trans(Tween.TRANS_LINEAR).set_ease(Tween.EASE_IN)
	await tween.finished
	change_state(State.FINISHED)


func change_state(new_state) -> void:
	if tween:
		tween.kill()
	current_state = new_state


func empty_dialogue() -> void:
	dialogues = []


func toggle_end_text() -> void:
	end.text = "▼"
	if tween:
		tween.kill()
	tween = create_tween().set_loops()
	tween.tween_property(end, "visible", false, 1.0).from(true)


func dialogue_empty() -> bool:
	return dialogues.is_empty()
