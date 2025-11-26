extends Label

@export
var time_left = 120

signal times_up

func _ready() -> void:
	$"Timer".timeout.connect(func():
		time_left -= 1
		text = "Dawn in \n"+str(time_left)+" Seconds"
		if time_left <= 0:
			times_up.emit())
