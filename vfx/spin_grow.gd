extends Label

func _ready() -> void:
	scale = Vector2(0.1, 0.1)

func _process(delta: float) -> void:
	rotation = lerp(rotation, 6.75, delta)
	scale = scale.lerp(Vector2(1,1), delta)
