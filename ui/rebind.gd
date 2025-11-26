extends Button

@export
var action: String = ""

var but_pressed: bool = false

func _unhandled_input(event: InputEvent) -> void:
	if event.is_pressed:
		if but_pressed:
			if event is InputEventJoypadMotion:
				if abs(event.axis_value) < 0.5:
					return
			UI_SFX.play()
			InputMap.action_erase_events(action)
			InputMap.action_add_event(action, event)
			text = event.as_text()
			grab_focus()
			but_pressed = false

func _ready() -> void:
	print(action)
	text = str(InputMap.action_get_events(action)[0].as_text())
	pressed.connect(func():
		UI_SFX.play()
		but_pressed = true
		text = "..."
		release_focus())
