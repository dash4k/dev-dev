extends StaticBody2D

@export_enum("carnation", "tulip", "rose", "orchid") var flower_type: String = "carnation"


func grabbed() -> void:
	queue_free()
