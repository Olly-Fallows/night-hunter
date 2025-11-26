extends RigidBody3D

func _ready() -> void:
	body_entered.connect(func(body):
		var explosion = preload("res://vfx/Explosion.tscn").instantiate()
		get_tree().current_scene.add_child(explosion)
		explosion.global_position = global_position
		var boom = preload("res://vfx/boom.tscn").instantiate()
		get_tree().current_scene.add_child(boom)
		boom.global_position = global_position
		var splosion = preload("res://player/splotion.tscn").instantiate()
		get_tree().current_scene.add_child(splosion)
		splosion.global_position = global_position
		queue_free())
