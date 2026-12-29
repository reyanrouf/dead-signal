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

@onready var camera_pivot: Node3D
