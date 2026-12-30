extends CharacterBody3D

@export var walk_speed: float = 4.2
@export var sprint_speed: float = 6
.8
@export var jump_velocity: float = 4.8
@export var mouse_sensitivity: float = 0.0025
@export var bob_speed: float = 10.0
@export var bob_amount: float = 0.045

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var _bob_time: float = 0.0
var _base_cam_y: float = 0.0
var inventory: Array[String] = []

@onready var camera_pivot: Node3D = $CameraPivot@onready var camera: Camera3D = $CameraPivot/Camera3D@onready var flashlight: SpotLight3D = $CameraPivot/Camera3D/Flashlight
@onready var interact_ray: RayCast3D = $CameraPivot/Camera3D/InteractRay
@onready var prompt_label: Label = $HUD/PromptLabel

func _ready() -> void:
	add_to_group("player")
	_base_cam_y = camera.position.y
	prompt_label.text = ""
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	
	func _input(event: InputEvent) -> void:
		if event.is_action_pressed("ui_cancel") or (
