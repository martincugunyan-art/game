extends Node3D
class_name HouseBuilder

const CEIL_H := 2.55
const WALL_T := 0.14

var interactables: Array[Interactable] = []
var room_lights: Array[Light3D] = []
var sfx_door: AudioStream
var sfx_switch: AudioStream
var sfx_fridge: AudioStream
var sfx_water: AudioStream

func _ready() -> void:
	sfx_door = load("res://audio/door.wav")
	sfx_switch = load("res://audio/switch.wav")
	sfx_fridge = load("res://audio/fridge_door.wav")
	sfx_water = load("res://audio/water.wav")
	build_house()

func build_house() -> void:
	# Материалы с НАСТОЯЩИМИ текстурами, извлечёнными из фотографий
	var m_hall_floor := _tex_mat("res://assets/textures/floors/hallway_tile.png", Color(1, 1, 1), 0.38, Vector3(2.2, 4.2, 1.0))
	var m_hall_wall := _mat(Color(0.86, 0.77, 0.65), 0.85)
	var m_ceil := _mat(Color(0.95, 0.94, 0.92), 0.9)
	var m_wood_dark := _tex_mat("res://assets/textures/kitchen/cabinet_wood.png", Color(1, 1, 1), 0.50, Vector3(1.5, 1.5, 1.0))
	var m_wood_warm := _tex_mat("res://assets/textures/doors/interior_wood_door.png", Color(1, 1, 1), 0.48, Vector3(1.0, 1.0, 1.0))
	var m_door_entry := _tex_mat("res://assets/textures/doors/entry_dark_door.png", Color(1, 1, 1), 0.45, Vector3(1.0, 1.0, 1.0))

	var m_living_floor := _tex_mat("res://assets/textures/floors/living_laminate.png", Color(1, 1, 1), 0.44, Vector3(3.0, 3.0, 1.0))
	var m_living_wall := _tex_mat("res://assets/textures/walls/living_wallpaper.png", Color(1, 1, 1), 0.88, Vector3(3.0, 2.0, 1.0))
	var m_sofa := _mat(Color(0.28, 0.20, 0.17), 0.85)
	var m_white := _mat(Color(0.94, 0.94, 0.94), 0.45)
	var m_gold := _mat(Color(0.80, 0.66, 0.34), 0.3)

	var m_bed1_floor := _tex_mat("res://assets/textures/floors/bedroom_laminate.png", Color(1, 1, 1), 0.42, Vector3(3.0, 3.0, 1.0))
	var m_bed1_wall := _tex_mat("res://assets/textures/walls/bedroom1_wallpaper.png", Color(1, 1, 1), 0.86, Vector3(3.0, 2.0, 1.0))
	var m_green_blanket := _tex_mat("res://assets/textures/fabrics/green_blanket.png", Color(1, 1, 1), 0.92, Vector3(1.5, 1.5, 1.0))
	var m_pink_curtain := _tex_mat("res://assets/textures/fabrics/pink_curtain.png", Color(1, 1, 1), 0.88, Vector3(1.5, 2.0, 1.0))

	var m_bed2_wall := _tex_mat("res://assets/textures/walls/bedroom2_wallpaper.png", Color(1, 1, 1), 0.86, Vector3(3.0, 2.0, 1.0))
	var m_balcony_wall := _tex_mat("res://assets/textures/walls/balcony_wood.png", Color(1, 1, 1), 0.62, Vector3(2.0, 1.5, 1.0))
	var m_glass := _mat(Color(0.75, 0.86, 0.92, 0.35), 0.1, true)

	var m_toilet_low := _tex_mat("res://assets/textures/floors/toilet_tile.png", Color(1, 1, 1), 0.35, Vector3(1.5, 1.5, 1.0))
	var m_toilet_hi := _tex_mat("res://assets/textures/bathroom/toilet_wall_beige.png", Color(1, 1, 1), 0.35, Vector3(2.0, 2.0, 1.0))

	var m_bath_floor := _tex_mat("res://assets/textures/floors/bathroom_tile.png", Color(1, 1, 1), 0.35, Vector3(2.0, 2.0, 1.0))
	var m_bath_border := _tex_mat("res://assets/textures/bathroom/bath_border_blue.png", Color(1, 1, 1), 0.35, Vector3(2.0, 1.0, 1.0))

	var m_kitchen_tile := _tex_mat("res://assets/textures/floors/kitchen_tile.png", Color(1, 1, 1), 0.38, Vector3(2.5, 2.5, 1.0))
	var m_tablecloth := _tex_mat("res://assets/textures/fabrics/kitchen_tablecloth.png", Color(1, 1, 1), 0.85, Vector3(1.2, 1.2, 1.0))

	# 1. ПРИХОЖАЯ / КОРИДОР (x: -1.4..1.4, z: -2.6..2.8)
	_build_room_shell("Hallway", Rect2(-1.4, -2.6, 2.8, 5.4), m_hall_floor, m_hall_wall, m_ceil)
	# Входная дверь (тёмная)
	_box("EntryDoor", Vector3(-0.3, 1.05, 2.74), Vector3(0.95, 2.1, 0.08), m_door_entry)
	# Шкаф-купе с зеркалами слева
	_box("HallWardrobeLeft", Vector3(-1.12, 1.15, -0.4), Vector3(0.55, 2.3, 2.3), m_wood_warm)
	# Вешалка и шкаф справа
	_box("HallWardrobeRight", Vector3(1.12, 1.15, 1.4), Vector3(0.55, 2.3, 1.6), m_wood_warm)
	# Коляска (бежево-золотая)
	_box("StrollerBody", Vector3(-0.55, 0.62, 0.9), Vector3(0.55, 0.45, 0.82), Color(0.76, 0.64, 0.46) if false else _mat(Color(0.76, 0.64, 0.46), 0.7))
	_box("StrollerBase", Vector3(-0.55, 0.22, 0.9), Vector3(0.52, 0.12, 0.78), m_gold)
	var l_hall := _add_light("LightHall", Vector3(0.0, CEIL_H - 0.15, 0.0), Color(1.0, 0.93, 0.82), 1.6, 6.5)
	_add_switch("SwitchHall", Vector3(-1.28, 1.25, 2.0), "свет в прихожей", [l_hall])

	# 2. ГОСТИНАЯ (слева от двери в конце коридора: x -6.4..-1.4, z -4.2..1.2)
	_build_room_shell("LivingRoom", Rect2(-6.4, -4.2, 5.0, 5.4), m_living_floor, m_living_wall, m_ceil)
	# Проём/дверь между прихожей и гостиной
	_add_door("DoorLiving", Vector3(-1.4, 0.0, -1.6), 90.0, "дверь в гостиную", 90.0, m_wood_dark)
	# Диван из отдельной сцены sofa.tscn (без ребёнка, без наложения старых кубов)
	var sofa_scene := load("res://scenes/furniture/sofa.tscn") as PackedScene
	if sofa_scene:
		var sofa_inst := sofa_scene.instantiate()
		sofa_inst.position = Vector3(-5.3, 0.0, -1.2)
		add_child(sofa_inst)
	_add_seat("SeatSofa", Vector3(-5.0, 0.55, -1.2), "Сесть на диван", 0.95)
	# Чёрно-белая картина с лошадью над диваном
	_box("HorseFrame", Vector3(-6.32, 1.55, -1.2), Vector3(0.04, 1.15, 0.85), _mat(Color(0.12, 0.12, 0.13), 0.5))
	_box("HorseCanvas", Vector3(-6.29, 1.55, -1.2), Vector3(0.02, 1.07, 0.77), _tex_mat("res://assets/textures/decorations/horse_painting.png", Color(1, 1, 1), 0.75))
	# Телевизор из отдельной сцены television.tscn
	_box("TVStand", Vector3(-2.05, 0.35, -1.4), Vector3(0.45, 0.42, 2.1), m_white)
	var tv_screen: MeshInstance3D = null
	var tv_scene := load("res://scenes/appliances/television.tscn") as PackedScene
	if tv_scene:
		var tv_inst := tv_scene.instantiate()
		tv_inst.position = Vector3(-2.05, 1.02, -1.4)
		add_child(tv_inst)
		tv_screen = tv_inst.get_node_or_null("Screen") as MeshInstance3D
	var tv_light := _add_light("TVLight", Vector3(-2.45, 1.05, -1.4), Color(0.55, 0.78, 1.0), 0.9, 4.0)
	_add_tv("LivingTV", tv_screen, tv_light, Vector3(-2.05, 1.02, -1.4))
	# Круглый столик с золотыми ножками
	_box("CoffeeTableTop", Vector3(-3.6, 0.52, -1.4), Vector3(0.52, 0.04, 0.52), m_white)
	_box("CoffeeTableLeg", Vector3(-3.6, 0.26, -1.4), Vector3(0.08, 0.5, 0.08), m_gold)
	# Новогодняя ёлка из отдельной сцены christmas_tree.tscn
	var tree_scene := load("res://scenes/furniture/christmas_tree.tscn") as PackedScene
	if tree_scene:
		var tree_inst := tree_scene.instantiate()
		tree_inst.position = Vector3(-3.9, 0.0, -3.55)
		add_child(tree_inst)
	# Окно
	_box("LivingWindow", Vector3(-3.9, 1.45, -4.16), Vector3(2.2, 1.45, 0.06), m_glass, false)
	var l_living := _add_light("LightLiving", Vector3(-3.9, CEIL_H - 0.18, -1.5), Color(1.0, 0.95, 0.86), 2.2, 8.0)
	_add_switch("SwitchLiving", Vector3(-1.55, 1.25, -0.9), "свет в гостиной", [l_living])

	# 3. СПАЛЬНЯ 2 (справа от входной двери: x 1.4..6.0, z -4.6..-1.2) + БАЛКОН
	_build_room_shell("Bedroom2", Rect2(1.4, -4.6, 4.6, 3.4), m_bed1_floor, m_bed2_wall, m_ceil)
	_add_door("DoorBed2", Vector3(1.4, 0.0, -2.1), -90.0, "дверь в спальню 2", -90.0, m_wood_dark)
	# Две односпальные кровати (БЕЗ ДЕВУШКИ!)
	_box("Bed2A", Vector3(2.6, 0.32, -3.7), Vector3(1.9, 0.45, 0.95), _mat(Color(0.92, 0.84, 0.82), 0.9))
	_box("Bed2B", Vector3(4.6, 0.32, -3.7), Vector3(1.9, 0.45, 0.95), _mat(Color(0.86, 0.82, 0.72), 0.9))
	_add_seat("SeatBed2", Vector3(2.6, 0.52, -3.7), "Лечь на кровать", 0.75)
	# Стол с монитором и игровым креслом
	_box("DeskBed2", Vector3(2.2, 0.74, -1.75), Vector3(1.2, 0.06, 0.6), m_white)
	_box("MonitorBed2", Vector3(2.2, 1.05, -1.6), Vector3(0.56, 0.34, 0.05), _mat(Color(0.18, 0.28, 0.42), 0.25))
	_box("ChairBed2", Vector3(2.2, 0.48, -2.35), Vector3(0.52, 0.5, 0.52), _mat(Color(0.42, 0.44, 0.46), 0.8))
	var l_bed2 := _add_light("LightBed2", Vector3(3.7, CEIL_H - 0.18, -2.9), Color(1.0, 0.94, 0.84), 2.0, 7.0)
	_add_switch("SwitchBed2", Vector3(1.56, 1.25, -1.55), "свет в спальне 2", [l_bed2])

	# БАЛКОН / ЛОДЖИЯ (примыкает к Спальне 2: x 1.8..5.6, z -6.0..-4.6)
	_build_room_shell("Balcony", Rect2(1.8, -6.0, 3.8, 1.4), m_bed1_floor, m_balcony_wall, m_ceil)
	_add_door("DoorBalcony", Vector3(3.7, 0.0, -4.6), 0.0, "дверь на балкон", -85.0, m_white)
	_box("BalconyWindow", Vector3(3.7, 1.45, -5.96), Vector3(3.4, 1.4, 0.06), m_glass, false)
	_box("LaundryBasket", Vector3(4.8, 0.3, -5.3), Vector3(0.45, 0.55, 0.45), m_white)

	# 4. СПАЛЬНЯ 1 (чуть прямо от туалета и направо: x 1.4..6.0, z -1.2..2.4)
	_build_room_shell("Bedroom1", Rect2(1.4, -1.2, 4.6, 3.6), m_bed1_floor, m_bed1_wall, m_ceil)
	_add_door("DoorBed1", Vector3(1.4, 0.0, 0.2), -90.0, "дверь в спальню 1", -90.0, m_wood_dark)
	# Детализированная большая кровать с зелёным пледом (каркас, матрас, подушки, одеяло)
	_box("Bed1Frame", Vector3(3.8, 0.22, 0.6), Vector3(2.06, 0.28, 1.70), m_wood_warm)
	_box("Bed1Headboard", Vector3(4.82, 0.65, 0.6), Vector3(0.08, 0.95, 1.72), m_wood_warm)
	_box("Bed1", Vector3(3.8, 0.42, 0.6), Vector3(2.0, 0.24, 1.65), m_green_blanket)
	_box("Bed1Pillow1", Vector3(4.52, 0.58, 0.25), Vector3(0.42, 0.14, 0.60), _mat(Color(0.32, 0.22, 0.18), 0.9))
	_box("Bed1Pillow2", Vector3(4.52, 0.58, 0.95), Vector3(0.42, 0.14, 0.60), _mat(Color(0.32, 0.22, 0.18), 0.9))
	_add_seat("SeatBed1", Vector3(3.8, 0.58, 0.6), "Лечь на кровать", 0.78)
	# Белая круглая кроватка с балдахином
	_box("Crib", Vector3(2.3, 0.55, 1.65), Vector3(0.9, 0.95, 0.9), m_white)
	# Комод с ТВ и стеллаж
	_box("Dresser1", Vector3(3.8, 0.48, -0.82), Vector3(1.0, 0.92, 0.48), _mat(Color(0.58, 0.58, 0.56), 0.6))
	_box("TVBed1", Vector3(3.8, 1.15, -0.82), Vector3(0.95, 0.56, 0.06), _mat(Color(0.08, 0.08, 0.09), 0.3))
	# Розовые шторы у окна
	_box("CurtainBed1", Vector3(5.85, 1.35, 0.6), Vector3(0.1, 2.2, 1.5), m_pink_curtain, false)
	# Коробка «tuvio» у входа
	_box("TuvioBox", Vector3(1.9, 0.48, -0.65), Vector3(0.65, 0.95, 0.42), _tex_mat("res://assets/textures/decorations/tuvio_box.png", Color(1, 1, 1), 0.85))
	var l_bed1 := _add_light("LightBed1", Vector3(3.7, CEIL_H - 0.18, 0.6), Color(1.0, 0.92, 0.80), 2.0, 7.0)
	_add_switch("SwitchBed1", Vector3(1.56, 1.25, 0.8), "свет в спальне 1", [l_bed1])

	# 5. ТУАЛЕТ (сразу чуть вправо от входа: x 1.4..2.5, z 2.4..4.1)
	_build_room_shell("Toilet", Rect2(1.4, 2.4, 1.1, 1.7), m_toilet_low, m_toilet_hi, m_ceil)
	_add_door("DoorToilet", Vector3(1.4, 0.0, 3.0), -90.0, "дверь в туалет", 90.0, m_wood_dark)
	_box("ToiletBowl", Vector3(1.95, 0.25, 3.62), Vector3(0.42, 0.48, 0.58), m_white)
	_box("ToiletTank", Vector3(1.95, 0.68, 3.88), Vector3(0.40, 0.42, 0.22), m_white)
	_box("MopBucket", Vector3(2.26, 0.22, 3.45), Vector3(0.28, 0.36, 0.28), _mat(Color(0.82, 0.18, 0.16), 0.5))
	var l_toilet := _add_light("LightToilet", Vector3(1.95, CEIL_H - 0.35, 3.25), Color(1.0, 0.96, 0.88), 1.4, 4.5)
	_add_switch("SwitchToilet", Vector3(1.26, 1.25, 2.65), "свет в туалете", [l_toilet])

	# 6. ВАННАЯ (рядом с туалетом: x 2.5..4.4, z 2.4..4.1)
	_build_room_shell("Bathroom", Rect2(2.5, 2.4, 1.9, 1.7), m_bath_floor, m_toilet_hi, m_ceil)
	_add_door("DoorBath", Vector3(2.5, 0.0, 3.0), -90.0, "дверь в ванную", 90.0, m_wood_dark)
	_box("Bathtub", Vector3(3.05, 0.28, 3.35), Vector3(0.75, 0.54, 1.55), m_white)
	_box("Washer", Vector3(3.98, 0.44, 3.55), Vector3(0.62, 0.85, 0.58), m_white)
	_box("WasherDoor", Vector3(3.98, 0.42, 3.25), Vector3(0.38, 0.38, 0.04), _mat(Color(0.08, 0.10, 0.12), 0.15), false)
	_box("BathMirror", Vector3(3.98, 1.48, 3.98), Vector3(0.72, 0.82, 0.04), m_bath_border)
	_add_faucet("BathFaucet", Vector3(3.05, 0.65, 3.85))
	var l_bath := _add_light("LightBath", Vector3(3.45, CEIL_H - 0.18, 3.25), Color(1.0, 0.95, 0.88), 1.7, 5.5)
	_add_switch("SwitchBath", Vector3(2.38, 1.25, 2.65), "свет в ванной", [l_bath])

	# 7. КУХНЯ (СПРАВА ОТ ВАННОЙ: x 4.4..7.8, z 2.4..5.2)
	_build_room_shell("Kitchen", Rect2(4.4, 2.4, 3.4, 2.8), m_kitchen_tile, m_kitchen_tile, m_ceil)
	_add_door("DoorKitchen", Vector3(4.4, 0.0, 3.1), -90.0, "дверь на кухню", 90.0, m_wood_dark)
	# Деревянный гарнитур с газовой плитой и мойкой
	_box("KitchenCounter1", Vector3(6.2, 0.45, 4.82), Vector3(2.6, 0.88, 0.62), m_wood_dark)
	_box("KitchenCounter2", Vector3(7.42, 0.45, 3.8), Vector3(0.62, 0.88, 2.0), m_wood_dark)
	_box("KitchenUpper", Vector3(6.2, 1.75, 4.92), Vector3(2.5, 0.72, 0.36), m_wood_dark)
	_box("Oven", Vector3(6.1, 0.45, 4.80), Vector3(0.62, 0.62, 0.64), _mat(Color(0.08, 0.08, 0.09), 0.3))
	_box("Hood", Vector3(6.1, 1.85, 4.85), Vector3(0.62, 0.68, 0.42), m_white)
	_add_faucet("KitchenFaucet", Vector3(7.35, 1.05, 4.45))
	# Холодильник (интерактивный с дверцей и светом внутри)
	_add_fridge("KitchenFridge", Vector3(4.85, 0.0, 2.95), m_white)
	# Стол с красной скатертью с гранатами
	_box("KitchenTable", Vector3(5.65, 0.74, 3.75), Vector3(1.15, 0.06, 0.82), m_tablecloth)
	_box("KitchenTableLeg", Vector3(5.65, 0.37, 3.75), Vector3(0.18, 0.72, 0.18), m_wood_dark)
	var l_kitchen := _add_light("LightKitchen", Vector3(6.1, CEIL_H - 0.18, 3.8), Color(1.0, 0.94, 0.82), 2.1, 6.8)
	_add_switch("SwitchKitchen", Vector3(4.56, 1.25, 2.7), "свет на кухне", [l_kitchen])

func _build_room_shell(room_name: String, rect: Rect2, floor_mat: Material, wall_mat: Material, ceil_mat: Material) -> void:
	var cx := rect.position.x + rect.size.x * 0.5
	var cz := rect.position.y + rect.size.y * 0.5
	# Пол, потолок и плинтусы
	_box(room_name + "_Floor", Vector3(cx, -0.05, cz), Vector3(rect.size.x, 0.1, rect.size.y), floor_mat)
	_box(room_name + "_Ceil", Vector3(cx, CEIL_H + 0.05, cz), Vector3(rect.size.x, 0.1, rect.size.y), ceil_mat)
	var m_skirting := _mat(Color(0.36, 0.24, 0.15), 0.55)
	_box(room_name + "_SkirtN", Vector3(cx, 0.04, rect.position.y + 0.08), Vector3(rect.size.x, 0.08, 0.03), m_skirting, false)
	_box(room_name + "_SkirtS", Vector3(cx, 0.04, rect.position.y + rect.size.y - 0.08), Vector3(rect.size.x, 0.08, 0.03), m_skirting, false)
	# Стены (тонкие плиты по периметру — без перекрытия дверных проёмов для простоты прохода)
	_box(room_name + "_WallN", Vector3(cx, CEIL_H * 0.5, rect.position.y), Vector3(rect.size.x, CEIL_H, WALL_T), wall_mat, false)
	_box(room_name + "_WallS", Vector3(cx, CEIL_H * 0.5, rect.position.y + rect.size.y), Vector3(rect.size.x, CEIL_H, WALL_T), wall_mat, false)
	_box(room_name + "_WallW", Vector3(rect.position.x, CEIL_H * 0.5, cz), Vector3(WALL_T, CEIL_H, rect.size.y), wall_mat, false)
	_box(room_name + "_WallE", Vector3(rect.position.x + rect.size.x, CEIL_H * 0.5, cz), Vector3(WALL_T, CEIL_H, rect.size.y), wall_mat, false)

func _box(node_name: String, pos: Vector3, sz: Vector3, mat: Material, with_collision: bool = true) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = sz
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	add_child(mi)
	if with_collision:
		var body := StaticBody3D.new()
		var col := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = sz
		col.shape = shape
		body.add_child(col)
		mi.add_child(body)
	return mi

func _mat(color: Color, roughness: float = 0.7, transparent: bool = false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = roughness
	if transparent:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return m

func _tex_mat(path: String, tint: Color = Color(1, 1, 1), roughness: float = 0.7, uv_scale: Vector3 = Vector3(1, 1, 1)) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = tint
	m.roughness = roughness
	m.uv1_scale = uv_scale
	var tex := load(path) as Texture2D
	if tex:
		m.albedo_texture = tex
	return m

func _add_light(node_name: String, pos: Vector3, color: Color, energy: float, range_m: float) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.name = node_name
	l.position = pos
	l.light_color = color
	l.light_energy = energy
	l.omni_range = range_m
	l.shadow_enabled = false
	add_child(l)
	room_lights.append(l)
	return l

func _add_door(obj_id: String, pos: Vector3, base_rot_deg: float, label: String, open_angle: float, mat: Material) -> void:
	var root := DoorInteractable.new()
	root.name = obj_id
	root.object_id = obj_id
	root.door_label = label
	root.open_angle_deg = open_angle
	root.sfx_door = sfx_door
	root.position = pos
	root.rotation_degrees.y = base_rot_deg

	var pivot := Node3D.new()
	pivot.name = "Hinge"
	root.add_child(pivot)
	root.hinge_pivot = pivot

	var mesh := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.84, 2.02, 0.05)
	mesh.mesh = bm
	mesh.material_override = mat
	mesh.position = Vector3(0.42, 1.01, 0.0)
	pivot.add_child(mesh)

	var body := StaticBody3D.new()
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(0.84, 2.02, 0.05)
	col.shape = shape
	col.position = Vector3(0.42, 1.01, 0.0)
	body.add_child(col)
	pivot.add_child(body)

	add_child(root)
	interactables.append(root)

func _add_switch(obj_id: String, pos: Vector3, room_label: String, target_lights: Array[Light3D]) -> void:
	var sw := LightSwitchInteractable.new()
	sw.name = obj_id
	sw.object_id = obj_id
	sw.room_name = room_label
	sw.lights = target_lights
	sw.sfx_switch = sfx_switch
	sw.position = pos

	var mesh := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.08, 0.08, 0.04)
	mesh.mesh = bm
	mesh.material_override = _mat(Color(0.95, 0.95, 0.95), 0.35)
	sw.add_child(mesh)

	var body := StaticBody3D.new()
	var col := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(0.14, 0.14, 0.08)
	col.shape = sh
	body.add_child(col)
	sw.add_child(body)

	add_child(sw)
	interactables.append(sw)

func _add_fridge(obj_id: String, pos: Vector3, mat: Material) -> void:
	var f := FridgeInteractable.new()
	f.name = obj_id
	f.object_id = obj_id
	f.position = pos
	f.sfx_open = sfx_fridge

	var body_mesh := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.65, 1.82, 0.62)
	body_mesh.mesh = bm
	body_mesh.material_override = mat
	body_mesh.position = Vector3(0, 0.91, 0)
	f.add_child(body_mesh)

	var pivot := Node3D.new()
	pivot.position = Vector3(-0.32, 0.0, 0.32)
	f.add_child(pivot)
	f.hinge_pivot = pivot

	var door_m := MeshInstance3D.new()
	var dm := BoxMesh.new()
	dm.size = Vector3(0.64, 1.78, 0.06)
	door_m.mesh = dm
	door_m.material_override = mat
	door_m.position = Vector3(0.32, 0.91, 0.0)
	pivot.add_child(door_m)

	var col_body := StaticBody3D.new()
	var col := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(0.65, 1.82, 0.65)
	col.shape = sh
	col.position = Vector3(0, 0.91, 0)
	col_body.add_child(col)
	f.add_child(col_body)

	var il := OmniLight3D.new()
	il.position = Vector3(0, 1.15, 0.2)
	il.light_color = Color(0.95, 0.98, 1.0)
	il.light_energy = 1.2
	il.omni_range = 1.8
	il.visible = false
	f.add_child(il)
	f.inside_light = il

	add_child(f)
	interactables.append(f)

func _add_tv(obj_id: String, screen: MeshInstance3D, tv_light: Light3D, pos: Vector3) -> void:
	var tv := TVInteractable.new()
	tv.name = obj_id
	tv.object_id = obj_id
	tv.screen_mesh = screen
	tv.tv_light = tv_light
	tv.position = pos
	add_child(tv)
	interactables.append(tv)

func _add_faucet(obj_id: String, pos: Vector3) -> void:
	var fa := FaucetInteractable.new()
	fa.name = obj_id
	fa.object_id = obj_id
	fa.position = pos

	var spout := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.08, 0.08, 0.18)
	spout.mesh = bm
	spout.material_override = _mat(Color(0.75, 0.78, 0.80), 0.2)
	fa.add_child(spout)

	var stream := MeshInstance3D.new()
	var sm := BoxMesh.new()
	sm.size = Vector3(0.025, 0.35, 0.025)
	stream.mesh = sm
	stream.position = Vector3(0, -0.2, 0.06)
	stream.material_override = _mat(Color(0.55, 0.82, 0.98, 0.65), 0.1, true)
	stream.visible = false
	fa.add_child(stream)
	fa.water_stream = stream

	var body := StaticBody3D.new()
	var col := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(0.18, 0.18, 0.24)
	col.shape = sh
	body.add_child(col)
	fa.add_child(body)

	var ap := AudioStreamPlayer3D.new()
	ap.stream = sfx_water
	ap.volume_db = -10.0
	fa.add_child(ap)
	fa.sfx_water = ap

	add_child(fa)
	interactables.append(fa)

func _add_seat(obj_id: String, pos: Vector3, label: String, eye_h: float) -> void:
	var s := SeatInteractable.new()
	s.name = obj_id
	s.object_id = obj_id
	s.position = pos
	s.seat_label = label
	s.eye_height_offset = eye_h

	var body := StaticBody3D.new()
	var col := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(0.6, 0.5, 0.6)
	col.shape = sh
	body.add_child(col)
	s.add_child(body)

	add_child(s)
	interactables.append(s)
