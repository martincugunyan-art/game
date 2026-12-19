extends Interactable
class_name ToggleDeviceInteractable

@export var label_on: String = "Выключить"
@export var label_off: String = "Включить"
@export var target_light: Light3D
@export var target_mesh: MeshInstance3D
@export var emissive_on_color: Color = Color(1.0, 0.9, 0.7)
@export var sfx_toggle: AudioStream
@export var is_on: bool = false

func _ready() -> void:
	_apply()

func get_prompt() -> String:
	return "[E] " + (label_on if is_on else label_off)

func interact(player: Node) -> void:
	is_on = not is_on
	_apply()
	if sfx_toggle and player.has_method("play_sfx"):
		player.play_sfx(sfx_toggle, -7.0)

func _apply() -> void:
	if target_light:
		target_light.visible = is_on
	if target_mesh and target_mesh.material_override is StandardMaterial3D:
		var m := target_mesh.material_override as StandardMaterial3D
		m.emission_enabled = is_on
		if is_on:
			m.emission = emissive_on_color
			m.emission_energy_multiplier = 1.4
	prompt_text = get_prompt()

func get_state() -> Dictionary:
	return {"is_on": is_on}

func set_state(data: Dictionary) -> void:
	is_on = bool(data.get("is_on", false))
	_apply()
