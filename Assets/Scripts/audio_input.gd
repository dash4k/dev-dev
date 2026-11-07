extends HSlider

@export var bus_name: String = "Master"

var bus_index: int

func _ready() -> void:
	bus_index = AudioServer.get_bus_index(bus_name)
	
	min_value = 0.0
	max_value = 2.0
	step = 0.01
	
	value = db_to_linear(AudioServer.get_bus_volume_db(bus_index))


func _on_value_changed(new_value: float) -> void:
	AudioServer.set_bus_volume_db(bus_index, linear_to_db(new_value))
	AudioServer.set_bus_mute(bus_index, new_value <= 0.001)
