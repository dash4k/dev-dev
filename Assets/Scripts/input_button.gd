extends Control

@export var action_name: String = "jump"
@onready var label: Label = $HBoxContainer/Label
@onready var button: Button = $HBoxContainer/Button

var waiting_for_input := false

func _ready() -> void:
	button.toggle_mode = true
	button.toggled.connect(_on_toggled)
	update_text()

func _on_toggled(pressed_state: bool) -> void:
	waiting_for_input = pressed_state
	if pressed_state:
		button.text = "Press any key..."
		release_focus()

func _input(event: InputEvent) -> void:
	if not waiting_for_input:
		return
	
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_ESCAPE:
			cancel()
			return
		rebind(event)
	elif event is InputEventMouseButton and event.pressed:
		rebind(event)
	elif event is InputEventJoypadButton and event.pressed:
		rebind(event)

func rebind(event: InputEvent) -> void:
	InputMap.action_erase_events(action_name)
	InputMap.action_add_event(action_name, event)
	
	get_viewport().set_input_as_handled()
	finish()

func cancel() -> void:
	get_viewport().set_input_as_handled()
	finish()

func finish() -> void:
	waiting_for_input = false
	button.button_pressed = false
	update_text()

func update_text() -> void:
	var events := InputMap.action_get_events(action_name)
	if events.size() > 0:
		label.text = "%s:" % [action_name.capitalize()]
		button.text = "%s" % [events[0].as_text()]
	else:
		label.text = "%s:" % [action_name.capitalize()]
		button.text = "(unbound)"
