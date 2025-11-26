extends Control

var max_health: int
var health_mult: int = 25

func _ready():
	var player = get_tree().get_first_node_in_group("player")
	max_health = player.get_node("Health").max_health
	$max.size.x = max_health*health_mult+4
	$current.size.x = max_health*health_mult
	player.get_node("Health").health_changed.connect(func(health):
		print(health)
		$current.size.x = health*health_mult
		queue_redraw())
