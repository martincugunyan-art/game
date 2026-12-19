extends Interactable
class_name SeatInteractable

@export var seat_position: Vector3 = Vector3.ZERO
@export var seat_label: String = "Сесть"
@export var eye_height_offset: float = 0.85

func get_prompt() -> String:
	return "[E] " + seat_label

func interact(player: Node) -> void:
	if player.has_method("sit_at"):
		var world_pos := global_position + seat_position
		player.sit_at(world_pos, eye_height_offset)
