class_name StateMachine
extends Node

## Generic state machine, attach to character, then add one child Node per state underneath THIS node.

@export var initial_state: State

var current_state: State
var states: Dictionary = {}


func _ready() -> void:
	await owner.ready

	for child in get_children():
		if child is State:
			states[child.name.to_lower()] = child
			child.state_machine = self
			child.character = owner

	if initial_state:
		current_state = initial_state
		current_state.enter()
	else:
		push_warning("StateMachine has no initial_state set")


func physics_update(delta: float) -> void:
	if current_state:
		current_state.physics_update(delta)
	if GameManager.active_dialogue():
		if current_state != initial_state:
			transition_to(initial_state.name)
		return


func transition_to(state_name: String, msg: Dictionary = {}) -> void:
	if GameManager.active_dialogue():
		if state_name != initial_state.name:
			return

	var key := state_name.to_lower()

	if not states.has(key):
		push_error("StateMachine: no state named '%s'" % state_name)
		return

	if current_state == states[key]:
		return

	if current_state:
		current_state.exit()

	current_state = states[key]
	current_state.enter(msg)
