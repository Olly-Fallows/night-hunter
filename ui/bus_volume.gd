extends HSlider

@export
var focused: bool = false

@export
var bus: String = ""
@onready
var index = AudioServer.get_bus_index(bus)

func _ready() -> void:
	if focused:
		grab_focus()
	value = AudioServer.get_bus_volume_linear(index)
	value_changed.connect(on_value_changed)

func on_value_changed(value: float) -> void:
	AudioServer.set_bus_volume_linear(index, value)
	UI_SFX.play()
