extends CharacterBody3D

const SPEED = 8.0
const JUMP_VELOCITY = 4.5

var gravity = ProjectSettings.get_setting("physics/3d/default_gravity")

# Переменная для антигравитации
var is_antigravity: bool = false

@onready var camera_pivot = $CameraPivot

func _ready():
	# Скрываем курсор мыши во время игры
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event):
	# Вращение камеры и персонажа мышью
	if event is InputEventMouseMotion:
		rotate_y(-event.relative.x * 0.003)
		camera_pivot.rotate_x(-event.relative.y * 0.003)
		camera_pivot.rotation.x = clamp(camera_pivot.rotation.x, deg_to_rad(-60), deg_to_rad(60))

func _physics_process(delta):
	# Включение/выключение антигравитации на клавишу G
	if Input.is_action_just_pressed("ui_focus_next") or Input.is_key_pressed(KEY_G):
		is_antigravity = !is_antigravity

	# ЛОГИКА ГРАВИТАЦИИ
	if is_antigravity:
		# Когда включена антигравитация — робот плавно взлетает вверх!
		velocity.y = move_toward(velocity.y, 3.0, gravity * delta)
	else:
		# Обычная гравитация — тянет к земле
		if not is_on_floor():
			velocity.y -= gravity * delta

	# Прыжок на Пробел (работает, когда стоим на полу)
	if Input.is_action_just_pressed("ui_accept") and is_on_floor() and not is_antigravity:
		velocity.y = JUMP_VELOCITY

	# Вернуть курсор мыши на ESC
	if Input.is_action_just_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	# Движение (WASD / Стрелочки)
	var input_dir = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var direction = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)

	move_and_slide()
