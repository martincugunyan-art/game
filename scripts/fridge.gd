extends Interactable
class_name FridgeInteractable

@export var hinge_pivot: Node3D
@export var inside_light: Light3D
@export var sfx_open: AudioStream
@export var open_angle_deg: float = -100.0

var is_open: bool = false
var _cur_angle: float = 0.0

func _process(delta: float) -> void:
	var target := open_angle_deg if is_open else 0.0
	if not is_equal_approx(_cur_angle, target):
		_cur_angle = lerp(_cur_angle, target, clampf(delta * 6.0, 0.0, 1.0))
		if hinge_pivot:
			hinge_pivot.rotation_degrees.y = _cur_angle

func get_prompt() -> String:
	return "[E] Закрыть холодильник" if is_open else "[E] Открыть холодильник"

func interact(player: Node) -> void:
	is_open = not is_open
	if inside_light:
		inside_light.visible = is_open
	if sfx_open and player.has_method("play_sfx"):
		player.play_sfx(sfx_open, -7.0)

func get_state() -> Dictionary:
	return {"is_open": is_open}

func set_state(data: Dictionary) -> void:
	is_open = bool(data.get("is_open", false))
	_cur_angle = open_angle_deg if is_open else 0.0
	if hinge_pivot:
		hinge_pivot.rotation_degrees.y = _cur_angle
	if inside_light:
		inside_light.visible = is_open
