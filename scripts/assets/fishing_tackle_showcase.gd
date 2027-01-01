extends Node3D
# Independent asset inspection scene; no simulation dependency.
const TackleFactory = preload("res://scripts/assets/fishing_tackle_factory.gd")
const DetailFactory = preload("res://scripts/assets/fishing_tackle_detail_factory.gd")
const CATEGORIES := ["Rangkaian", "Joran", "Reel", "Senar", "Kail", "Simpul", "Pemberat", "Kambangan", "Umpan", "Serok"]
const VARIANTS := {
	"Kail": ["Standar", "Wide gap", "Heavy wire"],
	"Simpul": ["Ikatan kail", "Swivel", "Snap"],
	"Pemberat": ["Split shot", "Olive", "Pear"],
	"Kambangan": ["Slim", "Pear", "Sensitive"],
}
var _camera: Camera3D
var _model: Node3D
var _mats: Dictionary
var _category: String = "Rangkaian"
var _variant: int = 0
var _yaw: float = 0.12
var _pitch: float = 0.12
var _zoom: float = 1.0
var _radius: float = 1.0
var _target: Vector3 = Vector3.ZERO
var _heading: Label
var _variant_button: Button
var _buttons: Dictionary = {}
var _touch_id: int = -1
var _touch_pos: Vector2 = Vector2.ZERO
var _dragging: bool = false

func _ready() -> void:
	_setup_environment()
	_mats = TackleFactory.make_materials()
	_camera = Camera3D.new()
	_camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	_camera.near = 0.001
	_camera.far = 100.0
	add_child(_camera)
	_camera.current = true
	_setup_ui()
	select_asset("Rangkaian")
	get_viewport().size_changed.connect(_update_camera)
	print("GALATAMA Batch 1: 10 inspection categories ready.")

func _setup_environment() -> void:
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.075, 0.11, 0.10)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.82, 0.86, 0.78)
	env.ambient_light_energy = 1.15
	world.environment = env
	add_child(world)
	_light(Vector3(-35, -30, 0), Color(1.0, 0.91, 0.75), 1.3)
	_light(Vector3(-15, 130, 0), Color(0.70, 0.85, 0.83), 0.85)
	_light(Vector3(35, 35, 0), Color(0.75, 0.82, 0.87), 0.5)

func _light(angles: Vector3, tint: Color, energy: float) -> void:
	var light := DirectionalLight3D.new()
	light.rotation_degrees = angles
	light.light_color = tint
	light.light_energy = energy
	add_child(light)

func _setup_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 18)
	margin.add_theme_constant_override("margin_right", 18)
	margin.add_theme_constant_override("margin_top", 12)
	margin.add_theme_constant_override("margin_bottom", 12)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(margin)
	var layout := VBoxContainer.new()
	layout.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layout.add_theme_constant_override("separation", 7)
	margin.add_child(layout)
	var header := HBoxContainer.new()
	header.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layout.add_child(header)
	var title := Label.new()
	title.text = "GALATAMA  /  Bengkel Pancing"
	title.add_theme_font_size_override("font_size", 27)
	title.modulate = Color(0.97, 0.83, 0.51)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	var tag := Label.new()
	tag.text = "BATCH 1"
	tag.modulate = Color(0.68, 0.78, 0.70)
	header.add_child(tag)
	for row_index in range(2):
		var row := HBoxContainer.new()
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		layout.add_child(row)
		for i in range(5):
			var category: String = CATEGORIES[row_index * 5 + i]
			var button := _button(category)
			button.toggle_mode = true
			button.pressed.connect(select_asset.bind(category))
			_buttons[category] = button
			row.add_child(button)
	_heading = Label.new()
	_heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_heading.add_theme_font_size_override("font_size", 24)
	_heading.modulate = Color(0.96, 0.85, 0.62)
	layout.add_child(_heading)
	var space := Control.new()
	space.mouse_filter = Control.MOUSE_FILTER_IGNORE
	space.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_child(space)
	var help := Label.new()
	help.text = "Geser untuk memutar • gunakan + / − untuk zoom"
	help.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	help.modulate = Color(0.77, 0.83, 0.80)
	layout.add_child(help)
	var controls := HBoxContainer.new()
	controls.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layout.add_child(controls)
	_variant_button = _button("Varian")
	_variant_button.pressed.connect(_next_variant)
	controls.add_child(_variant_button)
	var minus := _button("−")
	minus.pressed.connect(_change_zoom.bind(0.8))
	controls.add_child(minus)
	var plus := _button("+")
	plus.pressed.connect(_change_zoom.bind(1.25))
	controls.add_child(plus)
	var reset := _button("Reset")
	reset.pressed.connect(_reset_camera)
	controls.add_child(reset)

func _button(label_text: String) -> Button:
	var button := Button.new()
	button.text = label_text
	button.custom_minimum_size = Vector2(0, 46)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.add_theme_font_size_override("font_size", 19)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.10, 0.17, 0.15)
	normal.border_color = Color(0.30, 0.39, 0.34)
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(7)
	var active := normal.duplicate() as StyleBoxFlat
	active.bg_color = Color(0.30, 0.29, 0.15)
	active.border_color = Color(0.86, 0.68, 0.30)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", active)
	button.add_theme_stylebox_override("pressed", active)
	return button

func select_asset(category: String, variant: int = 0) -> void:
	if not CATEGORIES.has(category):
		return
	_category = category
	_variant = clampi(variant, 0, 2) if VARIANTS.has(category) else 0
	if is_instance_valid(_model):
		remove_child(_model)
		_model.queue_free()
	_model = Node3D.new()
	_model.name = "InspectedAsset"
	add_child(_model)
	var m := _mats
	match category:
		"Rangkaian":
			_model.add_child(TackleFactory.create_full_rig())
		"Joran":
			TackleFactory.make_rod(_model, m)
		"Reel":
			TackleFactory.make_reel(_model, m)
		"Senar":
			# Two independent line samples connected by a barrel swivel.
			DetailFactory.create_swivel(_model, Vector3.ZERO, 1.0, m.metal)
			TackleFactory.cylinder_between(_model, Vector3(0, 0.15, 0), Vector3(0, 0.65, 0), 0.009, 0.009, m.line)
			TackleFactory.cylinder_between(_model, Vector3(0, -0.15, 0), Vector3(0, -0.65, 0), 0.004, 0.004, m.line)
		"Kail":
			DetailFactory.create_hook(_model, Vector3.ZERO, 1.0, _variant, m.metal)
		"Simpul":
			match _variant:
				0: DetailFactory.create_line_knot(_model, Vector3.ZERO, 1.0, m.line, m.metal)
				1: DetailFactory.create_swivel(_model, Vector3.ZERO, 1.0, m.metal)
				2: DetailFactory.create_snap(_model, Vector3.ZERO, 1.0, m.metal)
		"Pemberat":
			DetailFactory.create_sinker(_model, Vector3.ZERO, 1.0, _variant, m.sinker, m.metal)
		"Kambangan":
			DetailFactory.create_float(_model, Vector3.ZERO, 1.0, _variant, m.float_base, m.float_red, m.float_yellow)
		"Umpan":
			DetailFactory.create_bait(_model, Vector3.ZERO, 1.0, m.bait)
		"Serok":
			TackleFactory.make_net(_model, Vector3.ZERO, m)
	var bounds := _bounds(_model)
	_target = bounds.get_center()
	_radius = maxf(0.02, bounds.size.length() * 0.5)
	_heading.text = category + ("  ·  " + VARIANTS[category][_variant] if VARIANTS.has(category) else "")
	_variant_button.text = "Varian %d/3" % (_variant + 1) if VARIANTS.has(category) else "Satu model"
	_variant_button.disabled = not VARIANTS.has(category)
	for name in _buttons:
		_buttons[name].set_pressed_no_signal(name == category)
	_reset_camera()

func _bounds(node: Node3D) -> AABB:
	var found := false
	var result := AABB()
	for item in node.find_children("*", "MeshInstance3D", true, false):
		var instance := item as MeshInstance3D
		if instance.mesh == null:
			continue
		var box: AABB = instance.global_transform * instance.get_aabb()
		result = result.merge(box) if found else box
		found = true
	return result

func _reset_camera() -> void:
	_yaw = 0.13
	_pitch = 0.20 if _category != "Serok" else 0.60
	_zoom = 1.0
	_update_camera()

func _next_variant() -> void:
	if VARIANTS.has(_category):
		select_asset(_category, (_variant + 1) % 3)

func _change_zoom(factor: float) -> void:
	_zoom = clampf(_zoom * factor, 0.65, 3.0)
	_update_camera()

func _update_camera() -> void:
	if not is_instance_valid(_camera):
		return
	var dim := get_viewport().get_visible_rect().size
	var aspect := maxf(0.1, dim.x / maxf(dim.y, 1))
	var fit := maxf(1.0 / aspect, 1.0)
	_camera.size = _radius * 2.0 * fit / (0.60 * _zoom)
	var direction := Vector3(sin(_yaw) * cos(_pitch), sin(_pitch), cos(_yaw) * cos(_pitch))
	_camera.position = _target + direction * maxf(_radius * 3.5, 0.2)
	_camera.look_at(_target, Vector3.UP)
	_camera.v_offset = _camera.size * 0.045

func _orbit(delta: Vector2) -> void:
	_yaw -= delta.x * 0.007
	_pitch = clampf(_pitch + delta.y * 0.007, -1.35, 1.35)
	_update_camera()

func _unhandled_input(event: InputEvent) -> void:
	# Avoid double orbit when the preview maps touch to mouse for buttons.
	if (event is InputEventScreenTouch or event is InputEventScreenDrag) and ProjectSettings.get_setting("input_devices/pointing/emulate_mouse_from_touch", false):
		return
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			_dragging = event.pressed
		elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_change_zoom(1.12)
		elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_change_zoom(0.89)
	elif event is InputEventMouseMotion and _dragging and (event.button_mask & MOUSE_BUTTON_MASK_LEFT):
		_orbit(event.relative)
	elif event is InputEventScreenTouch:
		if event.pressed and _touch_id == -1:
			_touch_id = event.index
			_touch_pos = event.position
		elif not event.pressed and event.index == _touch_id:
			_touch_id = -1
	elif event is InputEventScreenDrag and event.index == _touch_id:
		_orbit(event.position - _touch_pos)
		_touch_pos = event.position
