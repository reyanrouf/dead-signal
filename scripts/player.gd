extends CharacterBody3D

@export var walk_speed: float = 4.2
@export var sprint_speed: float = 6.8
@export var jump_velocity: float = 4.8
@export var mouse_sensitivity: float = 0.0025
@export var bob_speed: float = 10.0
@export var bob_amount: float = 0.045

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var _bob_time: float = 0.0
var _base_cam_y: float = 0.0
var _ignore_mouse_frames: int = 0
var inventory: Array[String] = []
var _message_text: String = ""
var _message_timer: float = 0.0

@onready var camera_pivot: Node3D = $CameraPivot
@onready var camera: Camera3D = $CameraPivot/Camera3D
@onready var flashlight: SpotLight3D = $CameraPivot/Camera3D/Flashlight
@onready var interact_ray: RayCast3D = $CameraPivot/Camera3D/InteractRay
@onready var prompt_label: Label = $HUD/PromptLabel

func _ready() -> void:
	add_to_group("player")
	camera_pivot.rotation = Vector3.ZERO
	camera.rotation = Vector3.ZERO
	_base_cam_y = camera.position.y
	prompt_label.text = "Click game window to lock mouse"

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") or (event is InputEventKey and event.pressed and not event.echo and (event.keycode == KEY_ESCAPE or event.physical_keycode == KEY_ESCAPE)):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		get_viewport().set_input_as_handled()
		return

	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		_ignore_mouse_frames = 3
		prompt_label.text = ""
		get_viewport().set_input_as_handled()
		return

	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		if _ignore_mouse_frames > 0:
			_ignore_mouse_frames -= 1
			return
		if event.relative.length() > 120.0:
			return
		rotate_y(-event.relative.x * mouse_sensitivity)
		camera_pivot.rotate_x(-event.relative.y * mouse_sensitivity)
		camera_pivot.rotation.x = clampf(camera_pivot.rotation.x, deg_to_rad(-80.0), deg_to_rad(80.0))

	if event.is_action_pressed("flashlight") and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		flashlight.visible = not flashlight.visible

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta
	elif Input.is_action_just_pressed("jump"):
		velocity.y = jump_velocity

	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := (transform.basis * Vector3(input_dir.x, 0.0, input_dir.y)).normalized()
	var current_speed := sprint_speed if Input.is_action_pressed("sprint") else walk_speed

	if direction != Vector3.ZERO:
		velocity.x = direction.x * current_speed
		velocity.z = direction.z * current_speed
	else:
		velocity.x = move_toward(velocity.x, 0.0, current_speed * delta * 8.0)
		velocity.z = move_toward(velocity.z, 0.0, current_speed * delta * 8.0)

	move_and_slide()
	_update_headbob(delta, direction != Vector3.ZERO)
	if _message_timer > 0.0:
		_message_timer -= delta
	_update_interaction()

func _update_headbob(delta: float, is_moving: bool) -> void:
	if is_moving and is_on_floor():
		var mult := 1.4 if Input.is_action_pressed("sprint") else 1.0
		_bob_time += delta * bob_speed * mult
		camera.position.y = _base_cam_y + sin(_bob_time) * bob_amount
	else:
		camera.position.y = lerpf(camera.position.y, _base_cam_y, delta * 8.0)

func add_item(item_name: String) -> void:
	if item_name not in inventory:
		inventory.append(item_name)
	show_message("Picked up: " + item_name)

func has_item(item_name: String) -> bool:
	return item_name in inventory

func show_message(text: String, duration: float = 2.5) -> void:
	_message_text = text
	_message_timer = duration

func _update_interaction() -> void:
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return

	if not interact_ray.is_colliding():
		prompt_label.text = _message_text if _message_timer > 0.0 else ""
		return

	var target := interact_ray.get_collider()
	if target and target.has_method("interact"):
		if _message_timer > 0.0:
			prompt_label.text = _message_text
		elif target.has_method("get_prompt"):
			prompt_label.text = target.get_prompt()
		else:
			prompt_label.text = "Press E to Interact"

		if Input.is_action_just_pressed("interact"):
			target.interact()
	else:
		prompt_label.text = _message_text if _message_timer > 0.0 else ""
