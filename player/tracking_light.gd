extends OmniLight3D

var target: Node3D

func _ready() -> void:
	get_tree().create_timer(5).timeout.connect(func():
		queue_free())

func _physics_process(delta: float) -> void:
	if is_instance_valid(target):
		global_position = global_position.lerp(target.global_position, delta*2)
		global_position.y = target.global_position.y +1
	else:
		queue_free()
