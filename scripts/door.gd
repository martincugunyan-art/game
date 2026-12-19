extends Interactable
class_name DoorInteractable

@export var open_angle_deg: float = 90.0
@export var door_label: String = "дверь"
@export var hinge_pivot: Node3D
@export var sfx_door: AudioStream

var is_open: bool = false
var _current_angle: float = 0.0
var _target_angle: float = 0.0

func _ready() -> void:
	if hinge_pivot == null:
		hinge_pivot = self
	_update_prompt()

func _process(delta: float) -> void:
	if not is_equal_approx(_current_angle, _target_angle):
		_current_angle = lerp(_current_angle, _target_angle, clampf(delta * 5.0, 0.0, 1.0))
		hinge_pivot.rotation_degrees.y = _current_angle

func get_prompt() -> String:
	return "[E] Закрыть " + door_label if is_open else "[E] Открыть " + door_label

func interact(player: Node) -> void:
	is_open = not is_open
	_target_angle = open_angle_deg if is_open else 0.0
	_update_prompt()
	if sfx_door and player.has_method("play_sfx"):
		player.play_sfx(sfx_door, -8.0)

func _update_prompt() -> void:
	prompt_text = get_prompt()

func get_state() -> Dictionary:
	return {"is_open": is_open}

func set_state(data: Dictionary) -> void:
	is_open = bool(data.get("is_open", false))
	_target_angle = open_angle_deg if is_open else 0.0
	_current_angle = _target_angle
	if hinge_pivot:
		hinge_pivot.rotation_degrees.y = _current_angle
	_update_prompt()
