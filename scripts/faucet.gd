extends Interactable
class_name FaucetInteractable

@export var water_stream: Node3D
@export var sfx_water: AudioStreamPlayer3D
var is_running: bool = false

func _ready() -> void:
	if water_stream:
		water_stream.visible = false

func get_prompt() -> String:
	return "[E] Выключить воду" if is_running else "[E] Включить воду"

func interact(_player: Node) -> void:
	is_running = not is_running
	if water_stream:
		water_stream.visible = is_running
	if sfx_water:
		if is_running:
			sfx_water.play()
		else:
			sfx_water.stop()
	prompt_text = get_prompt()

func get_state() -> Dictionary:
	return {"is_running": is_running}

func set_state(data: Dictionary) -> void:
	is_running = bool(data.get("is_running", false))
	if water_stream:
		water_stream.visible = is_running
	if sfx_water:
		if is_running:
			sfx_water.play()
		else:
			sfx_water.stop()
