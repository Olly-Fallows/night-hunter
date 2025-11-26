extends Node3D

var mobs_left: int = 0
@export
var next_level: String = ""

func _ready() -> void:
	var mobs = get_tree().get_nodes_in_group("mob")
	mobs_left = mobs.size()
	for m in mobs:
		m.died.connect(func():
			mobs_left -= 1
			if mobs_left <= 0:
				win_condition())
	$Overlay/LevelTimer.times_up.connect(loose_condition)
	get_tree().get_first_node_in_group("player").get_node("Health").dead.connect(func():
		loose_condition())

func win_condition() -> void:
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var finish = preload("res://vfx/success.tscn").instantiate()
	var p_health = get_tree().get_first_node_in_group("player").get_node("Health")
	finish.damage_taken = float(p_health.max_health - p_health.health)
	finish.time_taken = float(120-$Overlay/LevelTimer.time_left)
	finish.max_combo = float($Overlay/Label.max_combo)
	finish.next_level = next_level
	add_child(finish)

func loose_condition() -> void:
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	add_child(preload("res://vfx/failed.tscn").instantiate())
