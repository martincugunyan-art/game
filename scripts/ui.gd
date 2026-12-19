extends CanvasLayer
class_name GameUI

signal start_game
signal continue_game
signal resume_game
signal quit_game
signal settings_changed(data: Dictionary)
signal time_of_day_changed(mode: String)

var _hud_root: Control
var _crosshair: ColorRect
var _prompt_label: Label
var _main_menu: PanelContainer
var _pause_menu: PanelContainer
var _settings_panel: PanelContainer
var _controls_panel: PanelContainer
var _fps_label: Label
var _hud_visible: bool = true
var _fps_visible: bool = false

func _ready() -> void:
	_build_ui()
	show_main_menu()

func _build_ui() -> void:
	# HUD
	_hud_root = Control.new()
	_hud_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_hud_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_hud_root)

	_crosshair = ColorRect.new()
	_crosshair.color = Color(1, 1, 1, 0.9)
	_crosshair.size = Vector2(4, 4)
	_crosshair.set_anchors_preset(Control.PRESET_CENTER)
	_crosshair.position = Vector2(-2, -2)
	_crosshair.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud_root.add_child(_crosshair)

	_prompt_label = Label.new()
	_prompt_label.text = ""
	_prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prompt_label.set_anchors_preset(Control.PRESET_CENTER)
	_prompt_label.position = Vector2(-220, 22)
	_prompt_label.size = Vector2(440, 32)
	_prompt_label.add_theme_font_size_override("font_size", 18)
	_prompt_label.add_theme_color_override("font_color", Color(1, 1, 1, 0.95))
	_prompt_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.75))
	_prompt_label.add_theme_constant_override("shadow_offset_x", 1)
	_prompt_label.add_theme_constant_override("shadow_offset_y", 1)
	_hud_root.add_child(_prompt_label)

	_fps_label = Label.new()
	_fps_label.text = "FPS: 60"
	_fps_label.position = Vector2(14, 10)
	_fps_label.add_theme_font_size_override("font_size", 16)
	_fps_label.add_theme_color_override("font_color", Color(0.95, 1.0, 0.9, 0.9))
	_fps_label.visible = false
	add_child(_fps_label)

	# Главное меню
	_main_menu = _make_panel()
	var mv := VBoxContainer.new()
	mv.add_theme_constant_override("separation", 12)
	_main_menu.add_child(mv)

	var title := Label.new()
	title.text = "Наш дом"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 30)
	mv.add_child(title)

	mv.add_child(_make_button("Начать игру", func(): start_game.emit()))
	mv.add_child(_make_button("Продолжить", func(): continue_game.emit()))
	mv.add_child(_make_button("Настройки", func(): _open_settings()))
	mv.add_child(_make_button("Управление", func(): _open_controls()))
	mv.add_child(_make_button("Выход", func(): quit_game.emit()))

	# Меню паузы
	_pause_menu = _make_panel()
	var pv := VBoxContainer.new()
	pv.add_theme_constant_override("separation", 10)
	_pause_menu.add_child(pv)

	var ptitle := Label.new()
	ptitle.text = "Пауза"
	ptitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ptitle.add_theme_font_size_override("font_size", 26)
	pv.add_child(ptitle)

	pv.add_child(_make_button("Продолжить", func(): resume_game.emit()))
	pv.add_child(_make_button("Настройки", func(): _open_settings()))
	pv.add_child(_make_button("Утро", func(): time_of_day_changed.emit("morning")))
	pv.add_child(_make_button("День", func(): time_of_day_changed.emit("day")))
	pv.add_child(_make_button("Вечер", func(): time_of_day_changed.emit("evening")))
	pv.add_child(_make_button("Ночь", func(): time_of_day_changed.emit("night")))
	pv.add_child(_make_button("Выйти из игры", func(): quit_game.emit()))

	# Настройки
	_settings_panel = _make_panel()
	var sv := VBoxContainer.new()
	sv.add_theme_constant_override("separation", 8)
	_settings_panel.add_child(sv)

	var stitle := Label.new()
	stitle.text = "Настройки"
	stitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stitle.add_theme_font_size_override("font_size", 24)
	sv.add_child(stitle)

	var qlabel := Label.new()
	qlabel.text = "Качество графики"
	sv.add_child(qlabel)
	var qopt := OptionButton.new()
	qopt.add_item("Очень низкие")
	qopt.add_item("Низкие")
	qopt.add_item("Средние")
	qopt.add_item("Высокие")
	qopt.selected = 1
	qopt.item_selected.connect(func(idx): settings_changed.emit({"quality": idx}))
	sv.add_child(qopt)

	var shadows := CheckBox.new()
	shadows.text = "Тени"
	shadows.button_pressed = true
	shadows.toggled.connect(func(v): settings_changed.emit({"shadows": v}))
	sv.add_child(shadows)

	var fs := CheckBox.new()
	fs.text = "Полноэкранный режим"
	fs.button_pressed = false
	fs.toggled.connect(func(v): settings_changed.emit({"fullscreen": v}))
	sv.add_child(fs)

	var slabel := Label.new()
	slabel.text = "Чувствительность мыши"
	sv.add_child(slabel)
	var sens := HSlider.new()
	sens.min_value = 0.0008
	sens.max_value = 0.005
	sens.step = 0.0002
	sens.value = 0.0022
	sens.value_changed.connect(func(v): settings_changed.emit({"sensitivity": v}))
	sv.add_child(sens)

	var vlabel := Label.new()
	vlabel.text = "Громкость"
	sv.add_child(vlabel)
	var vol := HSlider.new()
	vol.min_value = 0.0
	vol.max_value = 1.0
	vol.step = 0.05
	vol.value = 0.8
	vol.value_changed.connect(func(v): settings_changed.emit({"volume": v}))
	sv.add_child(vol)

	sv.add_child(_make_button("Назад", func():
		_settings_panel.visible = false
		if Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
			_pause_menu.visible = true
	))

	# Панель управления
	_controls_panel = _make_panel()
	var cv := VBoxContainer.new()
	cv.add_theme_constant_override("separation", 6)
	_controls_panel.add_child(cv)
	var ctitle := Label.new()
	ctitle.text = "Управление"
	ctitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ctitle.add_theme_font_size_override("font_size", 24)
	cv.add_child(ctitle)
	var ctext := Label.new()
	ctext.text = "WASD — ходьба\nМышь — осмотр\nShift — бег\nCtrl — приседание\nE — взаимодействие\nF — взять предмет\nG — положить предмет\nПробел — встать\nF3 — показать FPS\nH — скрыть интерфейс\nF12 — скриншот\nEsc — пауза"
	ctext.add_theme_font_size_override("font_size", 15)
	cv.add_child(ctext)
	cv.add_child(_make_button("Назад", func():
		_controls_panel.visible = false
		_main_menu.visible = true
	))

func _process(_delta: float) -> void:
	if _fps_visible and _fps_label:
		_fps_label.text = "FPS: %d" % Engine.get_frames_per_second()

func toggle_fps() -> void:
	_fps_visible = not _fps_visible
	if _fps_label:
		_fps_label.visible = _fps_visible

func _open_controls() -> void:
	_main_menu.visible = false
	_pause_menu.visible = false
	_settings_panel.visible = false
	_controls_panel.visible = true

func _make_panel() -> PanelContainer:
	var p := PanelContainer.new()
	p.set_anchors_preset(Control.PRESET_CENTER)
	p.position = Vector2(-170, -190)
	p.custom_minimum_size = Vector2(340, 260)
	p.visible = false
	add_child(p)
	return p

func _make_button(text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(260, 40)
	b.pressed.connect(cb)
	return b

func _open_settings() -> void:
	_main_menu.visible = false
	_pause_menu.visible = false
	_settings_panel.visible = true

func set_prompt(text: String) -> void:
	_prompt_label.text = text

func toggle_hud() -> void:
	_hud_visible = not _hud_visible
	_hud_root.visible = _hud_visible

func show_main_menu() -> void:
	_main_menu.visible = true
	_pause_menu.visible = false
	_settings_panel.visible = false
	_hud_root.visible = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func show_pause_menu() -> void:
	_main_menu.visible = false
	_pause_menu.visible = true
	_settings_panel.visible = false
	_hud_root.visible = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func show_hud() -> void:
	_main_menu.visible = false
	_pause_menu.visible = false
	_settings_panel.visible = false
	_hud_root.visible = _hud_visible
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
