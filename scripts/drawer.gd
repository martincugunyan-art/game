extends Interactable
class_name DrawerInteractable

@export var drawer_label: String = "ящик"
@export var slide_offset: Vector3 = Vector3(0, 0, 0.32)
@export var target_node: Node3D
@export var sfx_slide: AudioStream

var is_open: bool = false
var _closed_pos: Vector3 = Vector3.ZERO
var _cur_t: float = 0.0

func _ready() -> void:
	if target_node == null:
		target_node = self
	_closed_pos = target_node.position

func _process(delta: float) -> void:
	var target_t := 1.0 if is_open else 0.0
	if not is_equal_approx(_cur_t, target_t):
		_cur_t = lerp(_cur_t, target_t, clampf(delta * 6.0, 0.0, 1.0))
		target_node.position = _closed_pos + slide_offset * _cur_t

func get_prompt() -> String:
	return ("[E] Закрыть " if is_open else "[E] Открыть ") + drawer_label

func interact(player: Node) -> void:
	is_open = not is_open
	if sfx_slide and player.has_method("play_sfx"):
		player.play_sfx(sfx_slide, -9.0)

func get_state() -> Dictionary:
	return {"is_open": is_open}

func set_state(data: Dictionary) -> void:
	is_open = bool(data.get("is_open", false))
	_cur_t = 1.0 if is_open else 0.0
	if target_node:
		target_node.position = _closed_pos + slide_offset * _cur_t
