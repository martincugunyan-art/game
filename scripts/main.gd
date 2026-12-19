extends Node3D

const SAVE_PATH := "user://save.json"

@onready var player: PlayerController = $Player
@onready var house: HouseBuilder = $House
@onready var ui: GameUI = $UI
@onready var sun: DirectionalLight3D = $Sun
@onready var world_env: WorldEnvironment = $WorldEnvironment

var _is_playing: bool = false

func _ready() -> void:
	player.prompt_changed.connect(ui.set_prompt)
	player.pause_requested.connect(_toggle_pause)
	ui.start_game.connect(_on_start_game)
	ui.continue_game.connect(_on_continue_game)
	ui.resume_game.connect(_on_resume_game)
	ui.quit_game.connect(_on_quit_game)
	ui.settings_changed.connect(_on_settings_changed)
	ui.time_of_day_changed.connect(_apply_time_of_day)
	_apply_time_of_day("day")
	var uargs := OS.get_cmdline_user_args()
	if "--capture-living-room" in uargs:
		call_deferred("_run_visual_test_living_room")
	elif "--capture-all-rooms" in uargs:
		call_deferred("_run_visual_test_all_rooms")

func _run_visual_test_living_room() -> void:
	_is_playing = true
	ui.show_hud()
	ui.toggle_hud()
	var dir_path := "user://visual_test"
	DirAccess.make_dir_recursive_absolute(dir_path)
	var shots := [
		["01_living_entrance.png", Vector3(-1.8, 0.1, -0.6), 1.1, "day"],
		["02_living_sofa.png", Vector3(-2.6, 0.1, -0.2), 1.35, "day"],
		["03_living_sofa_close.png", Vector3(-3.8, 0.1, -1.2), 1.57, "day"],
		["04_living_tv.png", Vector3(-4.2, 0.1, -1.4), -1.57, "day"],
		["05_living_tree.png", Vector3(-3.9, 0.1, -2.0), 0.0, "day"],
		["06_living_window.png", Vector3(-3.9, 0.1, -1.2), 0.0, "day"],
		["07_living_table.png", Vector3(-3.6, 0.1, 0.2), 0.0, "day"],
		["08_living_corner.png", Vector3(-5.8, 0.1, 0.8), -0.9, "day"],
		["09_living_evening.png", Vector3(-2.8, 0.1, 0.4), 0.65, "evening"],
		["10_living_night.png", Vector3(-2.8, 0.1, 0.4), 0.65, "night"],
	]
	var saved_files: Array = []
	for s in shots:
		_apply_time_of_day(s[3])
		player.global_position = s[1]
		player.rotation = Vector3(0, float(s[2]), 0)
		for _i in range(4):
			await get_tree().process_frame
		var img := get_viewport().get_texture().get_image()
		var fp := "%s/%s" % [dir_path, s[0]]
		img.save_png(fp)
		saved_files.append(s[0])

	var mesh_count := _count_nodes_by_class(house, "MeshInstance3D")
	var light_count := _count_nodes_by_class(house, "Light3D")
	var report := {
		"godot_version": Engine.get_version_info().string,
		"renderer": ProjectSettings.get_setting("rendering/renderer/rendering_method"),
		"resolution": [get_viewport().size.x, get_viewport().size.y],
		"mesh_instances": mesh_count,
		"lights": light_count,
		"screenshots_count": saved_files.size(),
		"screenshots": saved_files,
		"errors": []
	}
	var rf := FileAccess.open(dir_path + "/visual_report.json", FileAccess.WRITE)
	if rf:
		rf.store_string(JSON.stringify(report, "\t"))
		rf.close()
	get_tree().quit(0)

func _run_visual_test_all_rooms() -> void:
	_is_playing = true
	ui.show_hud()
	ui.toggle_hud()
	var dir_path := "user://visual_test_all"
	DirAccess.make_dir_recursive_absolute(dir_path)
	var shots := [
		# Гостиная (10)
		["living_01.png", Vector3(-1.8, 0.1, -0.6), 1.1, "day"],
		["living_02.png", Vector3(-2.6, 0.1, -0.2), 1.35, "day"],
		["living_03.png", Vector3(-3.8, 0.1, -1.2), 1.57, "day"],
		["living_04.png", Vector3(-4.2, 0.1, -1.4), -1.57, "day"],
		["living_05.png", Vector3(-3.9, 0.1, -2.0), 0.0, "day"],
		["living_06.png", Vector3(-3.9, 0.1, -1.2), 0.0, "day"],
		["living_07.png", Vector3(-3.6, 0.1, 0.2), 0.0, "day"],
		["living_08.png", Vector3(-5.8, 0.1, 0.8), -0.9, "day"],
		["living_09_evening.png", Vector3(-2.8, 0.1, 0.4), 0.65, "evening"],
		["living_10_night.png", Vector3(-2.8, 0.1, 0.4), 0.65, "night"],
		# Кухня (8)
		["kitchen_01.png", Vector3(4.9, 0.1, 3.0), 2.3, "day"],
		["kitchen_02.png", Vector3(5.6, 0.1, 2.9), 3.14, "day"],
		["kitchen_03.png", Vector3(6.8, 0.1, 3.0), 2.6, "day"],
		["kitchen_04.png", Vector3(5.2, 0.1, 4.3), -1.5, "day"],
		["kitchen_05.png", Vector3(6.5, 0.1, 4.2), -2.4, "day"],
		["kitchen_06.png", Vector3(5.1, 0.1, 3.8), -0.8, "day"],
		["kitchen_07_evening.png", Vector3(4.9, 0.1, 3.0), 2.3, "evening"],
		["kitchen_08_night.png", Vector3(4.9, 0.1, 3.0), 2.3, "night"],
		# Спальня 1 (6)
		["bedroom1_01.png", Vector3(2.0, 0.1, 0.2), -1.57, "day"],
		["bedroom1_02.png", Vector3(2.5, 0.1, -0.5), -2.1, "day"],
		["bedroom1_03.png", Vector3(5.2, 0.1, 0.6), 1.57, "day"],
		["bedroom1_04.png", Vector3(3.8, 0.1, 1.8), 0.0, "day"],
		["bedroom1_05_evening.png", Vector3(2.0, 0.1, 0.2), -1.57, "evening"],
		["bedroom1_06_night.png", Vector3(2.0, 0.1, 0.2), -1.57, "night"],
		# Спальня 2 (6)
		["bedroom2_01.png", Vector3(2.0, 0.1, -2.2), -1.1, "day"],
		["bedroom2_02.png", Vector3(5.2, 0.1, -2.2), 1.1, "day"],
		["bedroom2_03.png", Vector3(3.7, 0.1, -1.6), 0.0, "day"],
		["bedroom2_04.png", Vector3(3.7, 0.1, -3.5), 3.14, "day"],
		["bedroom2_05_evening.png", Vector3(2.0, 0.1, -2.2), -1.1, "evening"],
		["bedroom2_06_night.png", Vector3(2.0, 0.1, -2.2), -1.1, "night"],
		# Прихожая (5)
		["hallway_01.png", Vector3(0.0, 0.1, 2.3), 0.0, "day"],
		["hallway_02.png", Vector3(0.0, 0.1, 0.0), 3.14, "day"],
		["hallway_03.png", Vector3(0.4, 0.1, 1.5), 0.6, "day"],
		["hallway_04.png", Vector3(-0.4, 0.1, -1.5), 3.14, "day"],
		["hallway_05_evening.png", Vector3(0.0, 0.1, 2.3), 0.0, "evening"],
		# Балкон (3)
		["balcony_01.png", Vector3(2.5, 0.1, -5.2), -1.57, "day"],
		["balcony_02.png", Vector3(4.8, 0.1, -5.2), 1.57, "day"],
		["balcony_03.png", Vector3(3.7, 0.1, -5.2), 0.0, "evening"],
		# Ванная (4)
		["bathroom_01.png", Vector3(2.9, 0.1, 2.7), 3.14, "day"],
		["bathroom_02.png", Vector3(3.8, 0.1, 2.7), 3.14, "day"],
		["bathroom_03.png", Vector3(3.4, 0.1, 3.6), 0.0, "day"],
		["bathroom_04_night.png", Vector3(3.2, 0.1, 2.7), 3.14, "night"],
		# Туалет (3)
		["toilet_01.png", Vector3(1.95, 0.1, 2.65), 3.14, "day"],
		["toilet_02.png", Vector3(1.95, 0.1, 2.85), 3.14, "evening"],
		["toilet_03.png", Vector3(1.95, 0.1, 2.85), 3.14, "night"],
	]
	var saved_files: Array = []
	for s in shots:
		_apply_time_of_day(s[3])
		player.global_position = s[1]
		player.rotation = Vector3(0, float(s[2]), 0)
		for _i in range(3):
			await get_tree().process_frame
		var img := get_viewport().get_texture().get_image()
		img.save_png("%s/%s" % [dir_path, s[0]])
		saved_files.append(s[0])

	var report := {
		"godot_version": Engine.get_version_info().string,
		"renderer": ProjectSettings.get_setting("rendering/renderer/rendering_method"),
		"resolution": [get_viewport().size.x, get_viewport().size.y],
		"mesh_instances": _count_nodes_by_class(house, "MeshInstance3D"),
		"lights": _count_nodes_by_class(house, "Light3D"),
		"screenshots_count": saved_files.size(),
		"screenshots": saved_files,
	}
	var rf := FileAccess.open(dir_path + "/visual_report.json", FileAccess.WRITE)
	if rf:
		rf.store_string(JSON.stringify(report, "\t"))
		rf.close()
	get_tree().quit(0)

func _count_nodes_by_class(node: Node, cls_name: String) -> int:
	var c := 1 if node.is_class(cls_name) else 0
	for ch in node.get_children():
		c += _count_nodes_by_class(ch, cls_name)
	return c

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F3:
		ui.toggle_fps()
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F9:
		_capture_all_rooms()
		return
	if not _is_playing:
		return
	if event.is_action_pressed("toggle_hud"):
		ui.toggle_hud()
	elif event.is_action_pressed("screenshot"):
		var img := get_viewport().get_texture().get_image()
		var path := "user://screenshot_%d.png" % Time.get_unix_time_from_system()
		img.save_png(path)

func _capture_all_rooms() -> void:
	var saved_pos := player.global_position
	var saved_rot := player.rotation
	var dir_path := "user://screenshots"
	DirAccess.make_dir_recursive_absolute(dir_path)
	var shots := [
		["hallway", Vector3(0.0, 0.1, 2.2), 0.0],
		["living", Vector3(-3.0, 0.1, -0.2), 0.8],
		["bedroom1", Vector3(2.2, 0.1, 0.2), -1.5],
		["bedroom2", Vector3(2.4, 0.1, -2.5), -1.0],
		["balcony", Vector3(3.7, 0.1, -5.0), 0.0],
		["toilet", Vector3(1.95, 0.1, 2.7), 3.14],
		["bathroom", Vector3(3.2, 0.1, 2.7), 3.14],
		["kitchen", Vector3(5.2, 0.1, 3.0), 2.4],
	]
	for s in shots:
		player.global_position = s[1]
		player.rotation = Vector3(0, float(s[2]), 0)
		await get_tree().process_frame
		await get_tree().process_frame
		var img := get_viewport().get_texture().get_image()
		img.save_png("%s/%s.png" % [dir_path, s[0]])
	player.global_position = saved_pos
	player.rotation = saved_rot
	OS.shell_open(ProjectSettings.globalize_path(dir_path))

func _on_start_game() -> void:
	_is_playing = true
	player.global_position = Vector3(0.0, 0.1, 2.2)
	player.rotation = Vector3.ZERO
	ui.show_hud()

func _on_continue_game() -> void:
	_load_game()
	_is_playing = true
	ui.show_hud()

func _on_resume_game() -> void:
	ui.show_hud()

func _toggle_pause() -> void:
	if not _is_playing:
		return
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_save_game()
		ui.show_pause_menu()
	else:
		ui.show_hud()

func _on_quit_game() -> void:
	if _is_playing:
		_save_game()
	get_tree().quit()

func _on_settings_changed(data: Dictionary) -> void:
	if data.has("sensitivity"):
		player.mouse_sensitivity = float(data["sensitivity"])
	if data.has("volume"):
		var db := linear_to_db(maxf(0.001, float(data["volume"])))
		AudioServer.set_bus_volume_db(0, db)
	if data.has("shadows"):
		sun.shadow_enabled = bool(data["shadows"])
	if data.has("fullscreen"):
		DisplayServer.window_set_mode(
			DisplayServer.WINDOW_MODE_FULLSCREEN if bool(data["fullscreen"]) else DisplayServer.WINDOW_MODE_WINDOWED
		)
	if data.has("quality"):
		var q := int(data["quality"])
		sun.shadow_enabled = q >= 1
		get_viewport().scaling_3d_scale = [0.65, 0.85, 1.0, 1.0][clampi(q, 0, 3)]

func _apply_time_of_day(mode: String) -> void:
	match mode:
		"morning":
			sun.light_color = Color(1.0, 0.88, 0.72)
			sun.light_energy = 1.05
			world_env.environment.background_color = Color(0.76, 0.82, 0.90)
		"day":
			sun.light_color = Color(1.0, 0.97, 0.92)
			sun.light_energy = 1.35
			world_env.environment.background_color = Color(0.68, 0.80, 0.94)
		"evening":
			sun.light_color = Color(1.0, 0.68, 0.42)
			sun.light_energy = 0.75
			world_env.environment.background_color = Color(0.44, 0.36, 0.48)
		"night":
			sun.light_color = Color(0.32, 0.42, 0.62)
			sun.light_energy = 0.25
			world_env.environment.background_color = Color(0.06, 0.08, 0.14)

func _save_game() -> void:
	var state := {
		"player_pos": [player.global_position.x, player.global_position.y, player.global_position.z],
		"player_rot_y": player.rotation.y,
		"objects": {}
	}
	for obj in house.interactables:
		if obj.object_id != "":
			state["objects"][obj.object_id] = obj.get_state()
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(state))
		f.close()

func _load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return
	var parsed = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	if parsed.has("player_pos"):
		var p: Array = parsed["player_pos"]
		if p.size() == 3:
			player.global_position = Vector3(float(p[0]), float(p[1]), float(p[2]))
	if parsed.has("player_rot_y"):
		player.rotation.y = float(parsed["player_rot_y"])
	if parsed.has("objects"):
		var objs: Dictionary = parsed["objects"]
		for obj in house.interactables:
			if objs.has(obj.object_id):
				obj.set_state(objs[obj.object_id])
