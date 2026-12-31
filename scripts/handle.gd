extends StaticBody3D

@export var open_angle: float = 90.0
@export var open_time: float = 0.6

var is_open: bool = false
var _closed_y: float = 0.0
var _tween: Tween
func _ready() -> void:
	_closed_y = rotation_degrees.y
	
func get_prompt() -> String:
	return "Press E to Close" if is_open else "Press E to Open"
		
func interact() -> void:
	is_open = not is_open
	var target_y := _closed_y + (open_angle if is_open else 0.0)
			
	if _tween and _tween.is_running():
		_tween.kill()
				
		_tween = create_tween()
		_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		_tween.tween_property(self, "rotation_degrees:y", target_y, open_time)
