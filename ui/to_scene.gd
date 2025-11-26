extends Button

@export
var target: String = ""

@export
var focused: bool = false

func _ready() -> void:
	if focused:
		grab_focus()
	process_mode = Node.PROCESS_MODE_ALWAYS
	pressed.connect(func():
		UI_SFX.stop()
		UI_SFX.play()
		if target != "":
			get_tree().paused = false
			get_tree().change_scene_to_packed(load(target)))
	focus_entered.connect(func():
		UI_SFX.stop()
		UI_SFX.play())
