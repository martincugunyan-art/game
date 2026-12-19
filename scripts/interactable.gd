extends Node3D
class_name Interactable

@export var prompt_text: String = "[E] Взаимодействовать"
@export var can_pickup: bool = false
@export var object_id: String = ""

func get_prompt() -> String:
	return prompt_text

func interact(_player: Node) -> void:
	pass

func use_item(_player: Node) -> void:
	pass

func get_state() -> Dictionary:
	return {}

func set_state(_data: Dictionary) -> void:
	pass
