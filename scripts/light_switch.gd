extends Interactable
class_name LightSwitchInteractable

@export var room_name: String = "свет"
@export var lights: Array[Light3D] = []
@export var is_on: bool = true
@export var sfx_switch: AudioStream

func _ready() -> void:
	_apply()

func get_prompt() -> String:
	return ("[E] Выключить " if is_on else "[E] Включить ") + room_name

func interact(player: Node) -> void:
	is_on = not is_on
	_apply()
	if sfx_switch and player.has_method("play_sfx"):
		player.play_sfx(sfx_switch, -6.0)

func _apply() -> void:
	for l in lights:
		if is_instance_valid(l):
			l.visible = is_on
	prompt_text = get_prompt()

func get_state() -> Dictionary:
	return {"is_on": is_on}

func set_state(data: Dictionary) -> void:
	is_on = bool(data.get("is_on", true))
	_apply()
