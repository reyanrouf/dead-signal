extends OmniLight3D

@export var min_energy_multiplier: float = 0.25
@export var max_energy_multiplier: float = 1.05
@export var flicker_speed: float = 0.08
@export var blackout_chance: float = 0.08

var _base_energy: float = 0.8
var _timer: float = 0.0

func _ready() -> void:
	_base_energy = light_energy

func _process(delta: float) -> void:
	_timer -= delta
	if _timer <= 0.0:
		if randf() < blackout_chance:
			light_energy = _base_energy * randf_range(0.05, min_energy_multiplier)
			_timer = randf_range(0.05, 0.18)
		else:
			light_energy = _base_energy * randf_range(0.85, max_energy_multiplier)
			_timer = randf_range(flicker_speed, flicker_speed * 4.0)
