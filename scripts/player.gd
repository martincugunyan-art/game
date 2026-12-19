extends CharacterBody3D
class_name PlayerController

signal prompt_changed(text: String)
signal pause_requested

const WALK_SPEED := 3.0
const SPRINT_SPEED := 5.0
const CROUCH_SPEED := 1.6
const GRAVITY := 14.0
const STAND_EYE_HEIGHT := 1.65
const CROUCH_EYE_HEIGHT := 1.05

var mouse_sensitivity: float = 0.0022
var head_bob_enabled: bool = true
var eye_height_setting: float = STAND_EYE_HEIGHT
var is_seated: bool = false
var _saved_pos: Vector3 = Vector3.ZERO
var _target_eye_y: float = STAND_EYE_HEIGHT
var _bob_phase: float = 0.0
var _current_interactable: Interactable = null
var _held_item: Node3D = null
var _step_timer: float = 0.0

var sfx_step_wood: AudioStream
var sfx_step_tile: AudioStream

@onready var camera: Camera3D = $Camera3D
@onready var raycast: RayCast3D = $Camera3D/InteractRay
@onready var hold_point: Node3D = $Camera3D/HoldPoint
@onready var sfx_player: AudioStreamPlayer = $SFXPlayer

func _ready() -> void:
	sfx_step_wood = load("res://audio/step_wood.wav")
	sfx_step_tile = load("res://audio/step_tile.wav")
	camera.position.y = STAND_EYE_HEIGHT

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		pause_requested.emit()
		return

	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return

	if event is InputEventMouseMotion:
		rotate_y(-event.relative.x * mouse_sensitivity)
		camera.rotate_x(-event.relative.y * mouse_sensitivity)
		camera.rotation.x = clampf(camera.rotation.x, deg_to_rad(-80.0), deg_to_rad(80.0))

	if event.is_action_pressed("interact"):
		if _current_interactable and not is_seated:
			_current_interactable.interact(self)
	elif event.is_action_pressed("stand_up") and is_seated:
		stand_up()
	elif event.is_action_pressed("pickup") and _held_item == null:
		if _current_interactable and _current_interactable.can_pickup:
			_held_item = _current_interactable
			_held_item.get_parent().remove_child(_held_item)
			hold_point.add_child(_held_item)
			_held_item.position = Vector3.ZERO
			_held_item.rotation = Vector3.ZERO
	elif event.is_action_pressed("drop") and _held_item != null:
		var world := get_tree().current_scene
		var drop_pos := global_position + (-transform.basis.z * 0.9)
		drop_pos.y = maxf(0.2, drop_pos.y)
		hold_point.remove_child(_held_item)
		world.add_child(_held_item)
		_held_item.global_position = drop_pos
		_held_item = null

func _physics_process(delta: float) -> void:
	if is_seated:
		camera.position.y = lerp(camera.position.y, _target_eye_y, clampf(delta * 6.0, 0.0, 1.0))
		prompt_changed.emit("[Пробел] Встать")
		return

	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	var direction := (transform.basis * Vector3(input_dir.x, 0.0, input_dir.y)).normalized()
	var is_crouching := Input.is_action_pressed("crouch")
	var is_sprinting := Input.is_action_pressed("sprint") and not is_crouching

	var speed := WALK_SPEED
	if is_crouching:
		speed = CROUCH_SPEED
	elif is_sprinting:
		speed = SPRINT_SPEED

	_target_eye_y = CROUCH_EYE_HEIGHT if is_crouching else eye_height_setting
	var bob_offset := 0.0
	if direction != Vector3.ZERO and is_on_floor():
		velocity.x = lerp(velocity.x, direction.x * speed, clampf(delta * 9.0, 0.0, 1.0))
		velocity.z = lerp(velocity.z, direction.z * speed, clampf(delta * 9.0, 0.0, 1.0))
		if head_bob_enabled:
			_bob_phase += delta * (11.0 if is_sprinting else 7.5)
			bob_offset = sin(_bob_phase) * (0.032 if is_sprinting else 0.018)
		_step_timer -= delta
		if _step_timer <= 0.0:
			_step_timer = 0.34 if is_sprinting else (0.62 if is_crouching else 0.46)
			play_sfx(sfx_step_wood if global_position.z < -2.2 else sfx_step_tile, -16.0)
	else:
		velocity.x = move_toward(velocity.x, 0.0, speed * 9.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, speed * 9.0 * delta)
		_step_timer = 0.1
	camera.position.y = lerp(camera.position.y, _target_eye_y + bob_offset, clampf(delta * 10.0, 0.0, 1.0))

	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	else:
		velocity.y = 0.0

	move_and_slide()
	_update_raycast()

func _update_raycast() -> void:
	_current_interactable = null
	if raycast.is_colliding():
		var col := raycast.get_collider()
		var node: Node = col
		while node != null:
			if node is Interactable:
				_current_interactable = node
				break
			node = node.get_parent()
	if _current_interactable:
		prompt_changed.emit(_current_interactable.get_prompt())
	else:
		prompt_changed.emit("")

func sit_at(world_pos: Vector3, eye_height: float) -> void:
	_saved_pos = global_position
	global_position = Vector3(world_pos.x, _saved_pos.y, world_pos.z)
	_target_eye_y = eye_height
	is_seated = true

func stand_up() -> void:
	is_seated = false
	global_position = _saved_pos
	_target_eye_y = STAND_EYE_HEIGHT

func play_sfx(stream: AudioStream, volume_db: float = -8.0) -> void:
	if stream == null:
		return
	sfx_player.stream = stream
	sfx_player.volume_db = volume_db
	sfx_player.play()
