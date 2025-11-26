extends Node
class_name Health

@export
var max_health: float = 1
@onready
var health = max_health

signal dead
signal health_changed(health)
signal hit

func hurt(damage: float) -> void:
	hit.emit()
	health -= damage
	if health <= 0:
		dead.emit()
	health_changed.emit(health)
		
func heal(healing: float) -> void:
	health = min(health+healing, max_health)
	health_changed.emit(health)
