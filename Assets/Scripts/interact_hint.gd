extends Control

@onready var panel: Panel = $Panel
@onready var label: Label = $Panel/Label

var tween: Tween

func _ready() -> void:
	panel.visible = false


func show_hint() -> void:
	panel.modulate.a = 0.0
	panel.visible = true
	tween = create_tween()
	tween.tween_property(panel, "modulate:a", 1.0, 0.5).set_trans(Tween.TRANS_LINEAR).set_ease(Tween.EASE_IN)
	await tween.finished
	if tween:
		tween.kill()
	tween = create_tween().set_loops()
	tween.tween_property(label, "visible_ratio", 1.0, 2.0).from(0.86).set_trans(Tween.TRANS_LINEAR).set_ease(Tween.EASE_IN)


func hide_hint() -> void:
	panel.modulate.a = 1.0
	panel.visible = true
	if tween:
		tween.kill()
	tween = create_tween()
	tween.tween_property(panel, "modulate:a", 0.0, 0.5).set_trans(Tween.TRANS_LINEAR).set_ease(Tween.EASE_OUT)
