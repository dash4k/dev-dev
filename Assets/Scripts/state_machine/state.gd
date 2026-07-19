class_name State
extends Node

## Base class for all states. Every state script extends this and overrides the functions below.

var state_machine: StateMachine
var character: CharacterBody2D


# Runs ONCE, use this for one-time setup: play an animation, start a timer, etc.
func enter(_msg: Dictionary = {}) -> void:
	pass


# Runs ONCE, use this to clean up: stop a timer, disable a hitbox, etc.
func exit() -> void:
	pass


# Runs EVERY physics frame, use this for continous logic: reading input, moving the character, etc.
func physics_update(_delta: float) -> void:
	pass
