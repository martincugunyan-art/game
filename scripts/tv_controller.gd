extends Interactable
class_name TVInteractable

@export var screen_mesh: MeshInstance3D
@export var tv_light: Light3D
@export var is_on: bool = true

func _ready() -> void:
	_apply()

func get_prompt() -> String:
	return "[E] Выключить телевизор" if is_on else "[E] Включить телевизор"

func interact(_player: Node) -> void:
	is_on = not is_on
	_apply()

func _apply() -> void:
	if screen_mesh:
		var mat := screen_mesh.material_override as StandardMaterial3D
		if mat:
			mat.emission_enabled = is_on
			mat.albedo_color = Color(0.28, 0.56, 0.85) if is_on else Color(0.05, 0.05, 0.06)
	if tv_light:
		tv_light.visible = is_on
	prompt_text = get_prompt()

func get_state() -> Dictionary:
	return {"is_on": is_on}

func set_state(data: Dictionary) -> void:
	is_on = bool(data.get("is_on", true))
	_apply()
