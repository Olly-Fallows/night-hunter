extends CharacterBody3D

@onready
var cam_pivot = $CamOrigin
@onready
var ani = $Player/AnimationPlayer
@onready
var hitbox = $BoneAttachment3D/Sword/Hitbox/CollisionShape3D

@export
var sensitivity = 0.5

@export
var SPEED = 10
@export
var SPRINT = 1.5
@export
var ACCEL = 10

enum STATES {
	IDLE,
	RUNNING,
	ATTACKING,
	STUNNED,
	DODGING,
	THROWING
}
var state: STATES

func blank():
	pass
var queue_action: Callable = blank
var queue_clearer: SceneTreeTimer = null

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	$Hurtbox.area_entered.connect(func(box: Hitbox):
		ani.play("Player-animation/Hurt")
		$Hurt.play()
		state = STATES.STUNNED
		ani.animation_finished.connect(func(name):
			if name == "Player-animation/Hurt":
				state = STATES.IDLE)
		$Health.hurt(box.damage))
	
func _input(event) -> void:
	if event is InputEventMouseMotion:
		cam_pivot.rotation.x += deg_to_rad(-event.relative.y * sensitivity)
		cam_pivot.rotation.y += deg_to_rad(-event.relative.x * sensitivity)
		cam_pivot.rotation.x = clamp(cam_pivot.rotation.x, deg_to_rad(-90), deg_to_rad(45))
	if event.is_action_pressed("light_attack"):
		if state == STATES.IDLE or state == STATES.RUNNING:
			attack("Player-animation/Light_Attack_1")
		else:
			if ani.current_animation == "Player-animation/Light_Attack_1":
				add_to_queue(func():
					attack("Player-animation/Light_Attack_2"))
			else:
				add_to_queue(func():
					attack("Player-animation/Light_Attack_1"))
	if event.is_action_pressed("heavy_attack"):
		if state == STATES.IDLE or state == STATES.RUNNING:
			attack("Player-animation/Heavy_Attack")
		else:
			add_to_queue(func():
				attack("Player-animation/Heavy_Attack"))
	if event.is_action_pressed("throw_bomb"):
		if state == STATES.IDLE or state == STATES.RUNNING:
			throw_bomb()
		else:
			add_to_queue(func():
				throw_bomb())
		
		

func add_to_queue(event: Callable):
	if queue_clearer != null:
		queue_clearer.disconnect("timeout", empty_queue)
		queue_clearer = null
	queue_action = event
	queue_clearer = get_tree().create_timer(0.4)
	queue_clearer.timeout.connect(empty_queue)
	
func empty_queue():
		queue_action = blank
		queue_clearer = null

func attack(attack: StringName):
	$Slash.play()
	var input_dir = Input.get_vector("forward", "backward", "left", "right")
	if input_dir:
		var adjust_angle = Vector2(-1, 0).angle_to(input_dir)
		rotate_y(cam_pivot.rotation.y + adjust_angle)
		cam_pivot.rotation.y = 0-adjust_angle
	else:
		rotate_y(cam_pivot.rotation.y)
		cam_pivot.rotation.y = 0
	if attack == "Player-animation/Heavy_Attack":
		$BoneAttachment3D/Sword/Hitbox.damage = 3
	else:
		$BoneAttachment3D/Sword/Hitbox.damage = 1
	ani.play(attack)
	state = STATES.ATTACKING
	var direction = (
		transform.basis * Vector3(0, 0, 1)
	).normalized()
	velocity.z = -SPEED * direction.z
	velocity.x = -SPEED * direction.x
	ani.animation_finished.connect(func(name):
		if name == attack:
			state = STATES.IDLE)

func throw_bomb():
	ani.play("Player-animation/Throw")
	spawn_bomb.call_deferred()
	state = STATES.THROWING
	ani.animation_finished.connect(func(name):
		if name == "Player-animation/Throw":
			state = STATES.IDLE)

func spawn_bomb():
	await get_tree().physics_frame
	var bomb = preload("res://player/bomb.tscn").instantiate()
	get_tree().current_scene.add_child(bomb)
	bomb.global_position = $Player/Armature/Skeleton3D.to_global($Player/Armature/Skeleton3D.get_bone_global_pose(8).origin)
	var input_dir = Input.get_vector("forward", "backward", "left", "right")
	if input_dir:
		var adjust_angle = Vector2(-1, 0).angle_to(input_dir)
		rotate_y(cam_pivot.rotation.y + adjust_angle)
		cam_pivot.rotation.y = 0-adjust_angle
	else:
		rotate_y(cam_pivot.rotation.y)
		cam_pivot.rotation.y = 0
	bomb.linear_velocity = (transform.basis * Vector3(0, 0.5, -1).rotated(Vector3(1,0,0), cam_pivot.rotation.x)).normalized() * 10
	print(bomb.linear_velocity)

func joystick_cam(delta: float) -> void:
	var rot = Input.get_vector("look_left", "look_right", "look_up", "look_down")
	cam_pivot.rotation.x += deg_to_rad(-rot.y * sensitivity * delta * 500)
	cam_pivot.rotation.y += deg_to_rad(-rot.x * sensitivity * delta * 500)
	cam_pivot.rotation.x = clamp(cam_pivot.rotation.x, deg_to_rad(-90), deg_to_rad(45))

func calc_velocity(delta: float) -> void:
	var input_dir = Input.get_vector("forward", "backward", "left", "right")
	if input_dir:
		var adjust_angle = Vector2(-1, 0).angle_to(input_dir)
		rotate_y(cam_pivot.rotation.y + adjust_angle)
		cam_pivot.rotation.y = -adjust_angle
		if state == STATES.IDLE:
			state = STATES.RUNNING
		var direction = (
			transform.basis * Vector3(input_dir.y, 0, input_dir.x).rotated(Vector3(0, -1, 0), adjust_angle)
		).normalized()
		var speed = SPEED
		if Input.is_action_pressed("sprint"):
			speed *= SPRINT
		if direction:
			velocity.x = lerp(velocity.x, direction.x * speed, ACCEL * delta)
			velocity.z = lerp(velocity.z, direction.z * speed, ACCEL * delta)
			return
	else:
		if state == STATES.RUNNING:
			state = STATES.IDLE
	velocity.x = lerp(velocity.x, 0.0, ACCEL * 1.5 * delta)
	velocity.z = lerp(velocity.z, 0.0, ACCEL * 1.5 * delta)

func gravity(delta: float) -> void:
	velocity.y -= 100 * delta

func check_queue():
	if queue_action != blank:
		queue_action.call()

func _physics_process(delta: float) -> void:
	if state == STATES.IDLE or state == STATES.RUNNING:
		check_queue()
	joystick_cam(delta)
	gravity(delta)
	
	hitbox.disabled = state != STATES.ATTACKING
	
	match state:
		STATES.IDLE, STATES.RUNNING:
			calc_velocity(delta)
		STATES.ATTACKING, STATES.THROWING:
			velocity.x = lerp(velocity.x, 0.0, ACCEL * 0.5 * delta)
			velocity.z = lerp(velocity.z, 0.0, ACCEL * 0.5 * delta)
			
	
	move_and_slide()

func _process(delta: float) -> void:
	match state:
		STATES.IDLE:
			ani.play("Player-animation/Idle")
		STATES.RUNNING:
			if not $Walking.playing:
				$Walking.play()
			ani.play("Player-animation/Run", -1, velocity.length()/3)
	
	if state == STATES.RUNNING:
		if not $Walking.playing:
			$Walking.play()
	else:
		$Walking.stop()
