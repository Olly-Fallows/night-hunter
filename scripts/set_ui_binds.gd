extends Node

func _ready() -> void:
	InputMap.action_erase_events("ui_up")
	for e in InputMap.action_get_events("forward"):
		InputMap.action_add_event("ui_up", e)
	
	InputMap.action_erase_events("ui_down")
	for e in InputMap.action_get_events("backward"):
		InputMap.action_add_event("ui_down", e)
		
	InputMap.action_erase_events("ui_left")
	for e in InputMap.action_get_events("left"):
		InputMap.action_add_event("ui_left", e)
		
	InputMap.action_erase_events("ui_right")
	for e in InputMap.action_get_events("right"):
		InputMap.action_add_event("ui_right", e)
		
	InputMap.action_erase_events("ui_accept")
	for e in InputMap.action_get_events("ui"):
		InputMap.action_add_event("ui_accept", e)
