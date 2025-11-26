extends Button

func _ready() -> void:
	grab_focus()
	pressed.connect(func():
		get_tree().paused = false
		get_tree().reload_current_scene())
