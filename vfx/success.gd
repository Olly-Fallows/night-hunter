extends Control

var time_taken: float = 0.0
var damage_taken: float = 0.0
var max_combo: float = 0.0

var grade: String = ""

var next_level: String = ""

func _ready() -> void:
	var score: float = 0.0
	score += (90-time_taken)/90*100
	score -= damage_taken*10
	score += (max_combo/40.0)*50
	
	if score >= 100 and damage_taken < 1:
		grade = "A"
	elif score >= 80:
		grade = "B"
	elif score >= 60:
		grade = "C"
	else:
		grade = "D"
	
	$next_level.target = next_level
	
	get_tree().create_timer(1).timeout.connect(func():
		$time_taken.text = str(int(time_taken))
		$time_taken.visible = true)
	get_tree().create_timer(2).timeout.connect(func():
		$damage_taken.text = str(int(damage_taken))
		$damage_taken.visible = true)
	get_tree().create_timer(3).timeout.connect(func():
		$max_combo.text = str(int(max_combo))
		$max_combo.visible = true)
	get_tree().create_timer(4).timeout.connect(func():
		$grade.text = grade
		$grade.visible = true)
