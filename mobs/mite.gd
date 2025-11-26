extends CharacterBody3D

@onready
var player = get_tree().get_first_node_in_group("player")
@onready
var ani = $mite/AnimationPlayer

@export
var invon_time: float = 0.1

@export
var attack_cooldown: int = 2000
var last_attack: int = 0

@export
var SPEED = 4 - randf()*2

enum STATES{
	IDLE,
	WALKING,
	ATTACKING,
	STUNNED
}
var state: STATES = STATES.WALKING

var blood_vfx = preload("res://vfx/blood.tscn")
var dead_vfx = preload("res://vfx/dead.tscn")

signal died

func _ready() -> void:
	$Hurtbox.area_entered.connect(func(box: Hitbox):
		var blood = blood_vfx.instantiate()
		get_tree().current_scene.add_child(blood)
		blood.global_position = global_position
		look_at(Vector3(box.global_position.x, global_position.y, box.global_position.z))
		var direction = transform.basis * Vector3(0, 0, 1).normalized()
		velocity.x = direction.x * SPEED * 4
		velocity.z = direction.z * SPEED * 4
		state = STATES.STUNNED
		$Hitbox/CollisionShape3D.disabled = true
		$Health.hurt(box.damage)
		$Hurtbox/CollisionShape3D.disabled = true
		get_tree().create_timer(invon_time, false).timeout.connect(func():
			$Hurtbox/CollisionShape3D.disabled = false)
		get_tree().create_timer(0.25, false).timeout.connect(func():
			if state == STATES.STUNNED:
				state = STATES.WALKING))
	$Health.dead.connect(func():
		var dead = dead_vfx.instantiate()
		get_tree().current_scene.add_child(dead)
		dead.global_position = global_position
		died.emit()
		queue_free())
	$Timer.timeout.connect(func():
		var space = PhysicsServer3D.space_get_direct_state(get_world_3d().space)
		var query = PhysicsRayQueryParameters3D.create(global_position, player.global_position)
		var result = space.intersect_ray(query)
		if result.is_empty() and state == STATES.WALKING:
			state = STATES.IDLE
		elif not result.is_empty() and state == STATES.IDLE:
			state = STATES.WALKING
		)
	

func gravity(delta: float) -> void:
	velocity.y -= 100 * delta

func _physics_process(delta: float) -> void:
	gravity(delta)
	if (player.global_position - global_position).length() < 5 and Time.get_ticks_msec()-last_attack > attack_cooldown:
		last_attack = Time.get_ticks_msec()
		state = STATES.ATTACKING
		ani.play("mite-animation/attack")
		look_at(Vector3(player.global_position.x, global_position.y, player.global_position.z))
		
		ani.animation_finished.connect(func(animation):
			if animation == "mite-animation/attack":
				$Hitbox/CollisionShape3D.disabled = false
				var direction = transform.basis * Vector3(0, 0, -1).normalized()
				velocity.x = direction.x * SPEED * 8
				velocity.z = direction.z * SPEED * 8
				get_tree().create_timer(0.5, false).timeout.connect(func():
					$Hitbox/CollisionShape3D.disabled = true
					state = STATES.WALKING))
	match state:
		STATES.WALKING:
			look_at(Vector3(player.global_position.x, global_position.y, player.global_position.z))
			var direction = transform.basis * Vector3(0, 0, -1).normalized()
			velocity.x = direction.x * SPEED
			velocity.z = direction.z * SPEED
		STATES.STUNNED, STATES.ATTACKING:
			velocity.x = lerp(velocity.x, 0.0, delta*2)
			velocity.z = lerp(velocity.z, 0.0, delta*2)
	move_and_slide()
	
func _process(delta: float) -> void:
	match state:
		STATES.WALKING:
			ani.play("mite-animation/walk", -1, velocity.length())
		STATES.STUNNED:
			ani.stop()
