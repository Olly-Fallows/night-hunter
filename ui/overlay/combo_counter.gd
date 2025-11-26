extends Label

var count: int = 0
var timer: SceneTreeTimer

var max_combo = 0

var combo_time: float = 3

func _ready() -> void:
	var mobs = get_tree().get_nodes_in_group("mob")
	for m in mobs:
		m.get_node("Health").hit.connect(func():
			count += 1
			if count > max_combo:
				max_combo = count
			reset_timer()
			update_label())

func reset_timer():
	if timer != null:
		timer.disconnect("timeout", reset_count)
	timer = get_tree().create_timer(combo_time)
	timer.timeout.connect(reset_count)
	
func reset_count():
	if count > max_combo:
		max_combo = count
	count = 0
	update_label()

func update_label():
	text = str(count)
