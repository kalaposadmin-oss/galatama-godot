extends Node3D
const Activity = preload("res://scripts/arena/angler_activity.gd")
const World = preload("res://scripts/arena/arena_world.gd")
const Anglers = preload("res://scripts/arena/arena_anglers.gd")
var sim := Activity.new(randi())
var anglers: Node3D
var camera := Camera3D.new()
var clock := 0.0
var acc := 0.0
var hud_acc := 0.0
var overview := false
var low := false
var yaw := 1.17
var pitch := -0.10
var status: Label
var feed: Label
var camera_button: Button
var quality_button: Button
var old_fps: int

func _ready() -> void:
	old_fps = Engine.max_fps
	low = OS.has_feature("mobile")
	if OS.has_feature("web"):
		low = low or bool(JavaScriptBridge.eval("matchMedia('(pointer: coarse)').matches"))
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color("#95b6d5")
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color("#d7ded1")
	env.environment.ambient_light_energy = 0.9
	add_child(env)
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-48,-38,0)
	light.light_color = Color("#ffead0")
	light.light_energy = 1.35
	light.shadow_enabled = false
	add_child(light)
	add_child(World.new())
	anglers = Anglers.new()
	add_child(anglers)
	anglers.setup(sim.bots.size())
	camera.fov = 65
	camera.near = 0.05
	camera.far = 110.0
	add_child(camera)
	camera.current = true
	build_hud()
	apply_quality()
	update_camera()
	anglers.update_bots(sim.bots,camera.position,clock,low,true)
	print("ARENA PREVIEW READY: ",sim.bots.size()," NPC, 30 slots")

func _exit_tree() -> void:
	Engine.max_fps = old_fps

func _process(dt: float) -> void:
	clock += dt
	acc = minf(acc+dt,0.4)
	# Fixed 5 Hz activity state. A long suspended frame cannot create a catch storm.
	while acc >= 0.20:
		sim.step(0.20)
		acc -= 0.20
	anglers.update_bots(sim.bots,camera.position,clock,low)
	if not sim.events.is_empty():
		var e: Dictionary = sim.events[-1]
		feed.text = "Lapak %02d · %s" % [e.slot+1, ("Ikan %.2f kg" % e.weight) if e.caught else "Ikan lepas"]
		sim.events.clear()
	hud_acc += dt
	if hud_acc >= 0.5:
		hud_acc = 0.0
		status.text = "29 bot · 30 lapak   |   %d FPS   |   Detail %d / %d / %d" % [Engine.get_frames_per_second(),anglers.near_count,anglers.mid_count,anglers.far_count]

func apply_quality() -> void:
	get_viewport().scaling_3d_scale = 0.70 if low else 1.0
	Engine.max_fps = 30 if low else 60
	quality_button.text = "Kualitas: Ringan" if low else "Kualitas: Detail"

func toggle_quality() -> void:
	low = not low
	apply_quality()

func toggle_camera() -> void:
	overview = not overview
	yaw = 0 if overview else 1.17
	pitch = 0 if overview else -0.10
	camera_button.text = "Kembali ke lapak 08" if overview else "Lihat seluruh arena"
	update_camera()

func update_camera() -> void:
	if overview:
		camera.position = Vector3(26*sin(yaw+0.70),22+pitch*4,26*cos(yaw+0.70))
		camera.look_at(Vector3(0,0.3,0))
	else:
		camera.position = Activity.slot_position(Activity.PLAYER_SLOT)+Vector3(0,1.55,0.1)
		var direction := Vector3(sin(yaw)*cos(pitch),sin(pitch)-0.12,-cos(yaw)*cos(pitch))
		camera.look_at(camera.position+direction,Vector3.UP)

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventScreenDrag and not ProjectSettings.get_setting("input_devices/pointing/emulate_mouse_from_touch",false):
		move_view(e.relative)
	elif e is InputEventMouseMotion and (e.button_mask & MOUSE_BUTTON_MASK_LEFT):
		move_view(e.relative)

func move_view(relative: Vector2) -> void:
	yaw -= relative.x*0.004
	if not overview:
		yaw = clampf(yaw,-1.5,1.5)
	pitch = clampf(pitch-relative.y*0.003,-0.62,0.40)
	update_camera()

func button(title: String, callback: Callable) -> Button:
	var b := Button.new()
	b.text = title
	b.custom_minimum_size = Vector2(195,48)
	b.pressed.connect(callback)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#18372ff0")
	style.border_color = Color("#bba46b")
	style.set_border_width_all(1)
	style.set_corner_radius_all(7)
	b.add_theme_stylebox_override("normal",style)
	b.add_theme_stylebox_override("hover",style)
	return b

func build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for edge in ["left","right","top","bottom"]:
		margin.add_theme_constant_override("margin_"+edge,16)
	layer.add_child(margin)
	var column := VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(column)
	var panel := PanelContainer.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color("#152a25e8")
	bg.set_corner_radius_all(8)
	bg.content_margin_left = 14
	bg.content_margin_right = 14
	bg.content_margin_top = 9
	bg.content_margin_bottom = 9
	panel.add_theme_stylebox_override("panel",bg)
	panel.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	column.add_child(panel)
	var top := VBoxContainer.new()
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(top)
	var title := Label.new()
	title.text = "GALATAMA  /  Arena 30 Lapak"
	title.add_theme_color_override("font_color",Color("#ebd39a"))
	title.add_theme_font_size_override("font_size",25)
	top.add_child(title)
	status = Label.new()
	status.text = "29 bot · 30 lapak"
	top.add_child(status)
	feed = Label.new()
	feed.text = "Lapak 08 — geser layar untuk melihat sekitar"
	top.add_child(feed)
	var spacer := Control.new()
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(spacer)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(row)
	camera_button = button("Lihat seluruh arena",toggle_camera)
	row.add_child(camera_button)
	quality_button = button("Kualitas",toggle_quality)
	row.add_child(quality_button)
