extends StaticBody3D

@export var open_angle: float = 90.0
@export var open_speed: float = 6.0
@export var is_locked: bool = false
@export var required_key: String = "Front Door Key"

var is_open: bool = false
var _closed_y: float = 0.0
var _target_y: float = 0.0

func _ready() -> void:
	_closed_y = rotation.y
	_target_y = _closed_y
	
func _process(delta: float) -> void:
	rotation.y = lerp_angle(rotation.y, _target_y, min(delta * open_speed, 1.0))
		
func get_prompt() -> String:
	if is_locked:
		var player := get_tree().get_first_node_in_group("player")
		if player and player.has_method("has_item") and player.has_item(required_key):
			return "Press E to Unlock (%s)" % required_key
		return "Locked — Needs %s" % required_key
	return "Press E to Close" if is_open else "Press E to Open"
					
func interact() -> void:
	if is_locked:
		var player := get_tree().get_first_node_in_group("player")
		if player and player.has_method("has_item") and player.has_item(required_key):
			is_locked = false
			if player.has_method("show_message"):
				player.show_message("Unlocked with " + required_key + "!")
		else:
				if player and player.has_method("show_message"):
						player.show_message("It's locked. Find the " + required_key + ".")
				return
		is_open = not is_open
		_target_y = _closed_y + (deg_to_rad(open_angle) if is_open else 0.0)
		print("Door toggled -> open: ", is_open, " | target_deg: ", rad_to_deg(_target_y))
