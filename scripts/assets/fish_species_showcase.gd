extends Node3D
const Actor = preload("res://scripts/assets/fish_species_actor.gd")
const Factory = preload("res://scripts/assets/fish_species_factory.gd")
var actor: Node3D
var camera: Camera3D
var yaw: float = 0.12
var pitch: float = 0.12
var zoom: float = 1.0
var dragging: bool = false
var heading: Label
var mode_button: Button
var size_button: Button
var species_buttons: Array[Button] = []
var species_index: int = 0

func _ready() -> void:
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#142821")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#c8d2bd")
	env.ambient_light_energy = 0.83
	world.environment = env
	add_child(world)
	_light(Vector3(-32,-36,0),Color("#fff1d0"),1.6)
	_light(Vector3(-20,140,0),Color("#b4d6d8"),0.7)
	_light(Vector3(30,40,0),Color("#c3d6af"),0.55)
	camera = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.near = 0.01
	camera.far = 20.0
	add_child(camera)
	camera.current = true
	actor = Actor.new()
	add_child(actor)
	_setup_ui()
	select_species(0)
	get_viewport().size_changed.connect(_update_camera)
	print("GALATAMA Batch 2: fish species inspector ready.")

func _light(angles: Vector3,color: Color,energy: float) -> void:
	var light := DirectionalLight3D.new()
	light.rotation_degrees = angles
	light.light_color = color
	light.light_energy = energy
	add_child(light)

func _button(title: String) -> Button:
	var b := Button.new()
	b.text = title
	b.custom_minimum_size.y = 54
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.add_theme_font_size_override("font_size",21)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color("#233b30")
	normal.border_color = Color("#52665a")
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(8)
	var selected := normal.duplicate() as StyleBoxFlat
	selected.bg_color = Color("#585134")
	selected.border_color = Color("#d9bd72")
	b.add_theme_stylebox_override("normal",normal)
	b.add_theme_stylebox_override("hover",normal)
	b.add_theme_stylebox_override("pressed",selected)
	return b

func _setup_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for key in ["margin_left","margin_right","margin_top","margin_bottom"]:
		margin.add_theme_constant_override(key,18)
	layer.add_child(margin)
	var layout := VBoxContainer.new()
	layout.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layout.add_theme_constant_override("separation",9)
	margin.add_child(layout)
	var title := Label.new()
	title.text = "GALATAMA  /  Galeri Ikan"
	title.add_theme_font_size_override("font_size",27)
	title.modulate = Color("#e6cc8c")
	layout.add_child(title)
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layout.add_child(row)
	for i in range(Factory.SPECIES.size()):
		var b := _button(Factory.SPECIES[i])
		b.toggle_mode = true
		b.pressed.connect(select_species.bind(i))
		species_buttons.append(b)
		row.add_child(b)
	heading = Label.new()
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size",22)
	heading.modulate = Color("#e6cc8c")
	layout.add_child(heading)
	var space := Control.new()
	space.mouse_filter = Control.MOUSE_FILTER_IGNORE
	space.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_child(space)
	var help := Label.new()
	help.text = "Geser model untuk memutar   •   + / − untuk memperbesar"
	help.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	help.modulate = Color("#b5c8b9")
	layout.add_child(help)
	var row2 := HBoxContainer.new()
	row2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layout.add_child(row2)
	mode_button = _button("Gerak")
	mode_button.pressed.connect(_next_mode)
	row2.add_child(mode_button)
	size_button = _button("Ukuran")
	size_button.pressed.connect(_next_size)
	row2.add_child(size_button)
	var minus := _button("−")
	minus.pressed.connect(_change_zoom.bind(0.83))
	row2.add_child(minus)
	var plus := _button("+")
	plus.pressed.connect(_change_zoom.bind(1.20))
	row2.add_child(plus)
	var reset := _button("Reset")
	reset.pressed.connect(_reset)
	row2.add_child(reset)

func select_species(index: int) -> void:
	species_index = clampi(index,0,Factory.SPECIES.size()-1)
	actor.configure(Factory.SPECIES[species_index])
	for i in range(species_buttons.size()):
		species_buttons[i].set_pressed_no_signal(i == species_index)
	_reset()
	_refresh()

func _refresh() -> void:
	_update_camera()
	var names := ["Kecil","Sedang","Besar"]
	heading.text = actor.species + "  ·  " + names[actor.size_index] + "  ·  " + Actor.MODES[actor.mode]
	mode_button.text = "Gerak: " + Actor.MODES[actor.mode]
	size_button.text = "Ukuran: " + names[actor.size_index]

func _next_mode() -> void:
	actor.set_mode((actor.mode+1)%Actor.MODES.size())
	_refresh()

func _next_size() -> void:
	actor.set_size((actor.size_index+1)%Actor.SIZES.size())
	_refresh()

func _reset() -> void:
	yaw = 0.10
	pitch = 0.10
	zoom = 1.0
	_update_camera()

func _change_zoom(factor: float) -> void:
	zoom = clampf(zoom*factor,0.65,2.6)
	_update_camera()

func _update_camera() -> void:
	if not is_instance_valid(camera):
		return
	var dim := get_viewport().get_visible_rect().size
	var aspect := dim.x/maxf(dim.y,1)
	var frame := 1.88 if actor.species != "Lele" else 1.55
	if actor.mode == 4:
		frame = 2.90
	elif actor.size_index == 2 or absf(pitch) > 0.6:
		frame = 2.35
	camera.size = maxf(frame,2.65/maxf(aspect,0.5))/zoom
	camera.position = Vector3(sin(yaw)*cos(pitch),sin(pitch),cos(yaw)*cos(pitch))*5.0
	camera.look_at(Vector3.ZERO,Vector3.UP)
	camera.v_offset = 0.075

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			dragging = event.pressed
		elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_change_zoom(1.12)
		elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_change_zoom(0.89)
	elif event is InputEventMouseMotion and dragging and (event.button_mask & MOUSE_BUTTON_MASK_LEFT):
		_orbit(event.relative)
	elif event is InputEventScreenDrag and not ProjectSettings.get_setting("input_devices/pointing/emulate_mouse_from_touch",false):
		_orbit(event.relative)

func _orbit(delta: Vector2) -> void:
	yaw -= delta.x*0.007
	pitch = clampf(pitch+delta.y*0.007,-1.35,1.35)
	_update_camera()
