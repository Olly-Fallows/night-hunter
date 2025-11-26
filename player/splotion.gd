extends Hitbox

func _ready() -> void:
	get_tree().create_timer(0.5).timeout.connect(func():
		queue_free())
	area_entered.connect(func(_box):
		spawn_lights())

func spawn_lights():
	var mobs = get_overlapping_areas()
	print(mobs)
	for m in mobs:
		var light = preload("res://player/Tracking_Light.tscn").instantiate()
		get_tree().current_scene.add_child(light)
		light.global_position = global_position
		light.target = m
	
