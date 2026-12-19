extends Interactable
class_name PickupItemInteractable

@export var item_label: String = "предмет"

func _ready() -> void:
	can_pickup = true

func get_prompt() -> String:
	return "[F] Взять " + item_label
