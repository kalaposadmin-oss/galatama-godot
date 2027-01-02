extends Node3D
## This scene is a visual review instrument, never an entry point into gameplay.
const Angler = preload("res://scripts/arena/study/angler.gd")
const VIEWS := ["Sosok","Wajah","Reel","Joran"]
const NAVY := Color("#133e35")
const GOLD := Color("#ffd579")
const LIGHT := Color("#f8f8f1")
@onready var actor: Angler = $AnglerStudy
var camera := Camera3D.new()
var time := 0.
var playing := true
var view := 0
var yaw := .98
var pitch := .11
var zoom := 1.
var camera_buttons: Array[Button] = []
var actions: Array[Button] = []
var playback: Button
var normal := StyleBoxFlat.new()
var active := StyleBoxFlat.new()
var hint: Label
var playhead: ColorRect
var last_phase := -1
var previous_limit: int
var coarse := false

func _ready() -> void:
	previous_limit = Engine.max_fps
	coarse = OS.has_feature("mobile")
	if OS.has_feature("web"):
		coarse = coarse or bool(JavaScriptBridge.eval("matchMedia('(pointer: coarse)').matches"))
	Engine.max_fps = 30 if coarse else 60
	if coarse:
		get_viewport().scaling_3d_scale = .82
	camera.near = .012
	camera.far = 20.
	camera.fov = 32.
	add_child(camera)
	camera.current = true
	studio()
	interface_layer()
	select_view(0)
	update_study()
	print("ANGLER STUDY READY | ",actor.parts.size()," articulated batches")

func _exit_tree() -> void:
	Engine.max_fps = previous_limit

func studio() -> void:
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_CANVAS
	env.environment.background_canvas_max_layer = -1
	add_child(env)
	var bg := CanvasLayer.new()
	bg.layer = -1
	add_child(bg)
	var backdrop := TextureRect.new()
	bg.add_child(backdrop)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var gradient := GradientTexture2D.new()
	gradient.gradient = Gradient.new()
	gradient.gradient.colors = PackedColorArray([Color("#afc4bf"),Color("#ebe8d9")])
	gradient.fill_to = Vector2(0,1)
	backdrop.texture = gradient
	shadow(Vector3(.005,.0,.10),Vector2(1.52,1.85),.32)
	for side in [-1.,1.]:
		shadow(Vector3(.27*side,.001,.45-side*.052),Vector2(.29,.52),.54)
		for end in [-1.,1.]:
			shadow(Vector3(side*.17,.002,end*.17),Vector2(.17,.14),.58)

func shadow(at: Vector3, size: Vector2, opacity: float) -> void:
	var gradient := GradientTexture2D.new()
	gradient.width = 64
	gradient.height = 64
	gradient.gradient = Gradient.new()
	gradient.gradient.colors = PackedColorArray([Color(.045,.08,.061,opacity),Color(.045,.08,.061,0)])
	gradient.fill = GradientTexture2D.FILL_RADIAL
	gradient.fill_from = Vector2(.5,.5)
	gradient.fill_to = Vector2(.99,.5)
	var mat := StandardMaterial3D.new()
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_texture = gradient
	var plane := PlaneMesh.new()
	plane.size = size
	var node := MeshInstance3D.new()
	node.mesh = plane
	node.material_override = mat
	node.position = at
	add_child(node)

func interface_layer() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var hud := Control.new()
	layer.add_child(hud)
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	normal.bg_color = Color("#123a33f5")
	normal.set_corner_radius_all(12)
	active = normal.duplicate()
	active.bg_color = GOLD
	var title := Label.new()
	title.text = "GALATAMA"
	title.add_theme_color_override("font_color",NAVY)
	title.add_theme_font_size_override("font_size",32)
	title.position = Vector2(32,16)
	hud.add_child(title)
	hint = Label.new()
	hint.text = "Geser untuk memutar"
	hint.add_theme_color_override("font_color",NAVY)
	hint.add_theme_font_size_override("font_size",19)
	hint.position = Vector2(33,58)
	hud.add_child(hint)
	var views := HBoxContainer.new()
	hud.add_child(views)
	views.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	views.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	views.offset_right = -26
	views.offset_top = 21
	views.offset_left = -26
	for i in VIEWS.size():
		var b := place(views,VIEWS[i],select_view.bind(i),112)
		camera_buttons.append(b)
	var bar := HBoxContainer.new()
	hud.add_child(bar)
	bar.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	bar.grow_horizontal = Control.GROW_DIRECTION_BOTH
	bar.grow_vertical = Control.GROW_DIRECTION_BEGIN
	bar.offset_bottom = -21
	bar.offset_top = -21
	bar.add_theme_constant_override("separation",8)
	playback = place(bar,"Jeda",toggle,119)
	for i in Angler.TITLES.size():
		actions.append(place(bar,Angler.TITLES[i],jump.bind(i),150))
	playhead = ColorRect.new()
	playhead.color = GOLD.darkened(.12)
	playhead.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(playhead)
	playhead.anchor_top = 1
	playhead.anchor_bottom = 1
	playhead.offset_top = -5

func place(parent: Control, caption: String, callback: Callable, width: int) -> Button:
	var b := Button.new()
	b.text = caption
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(width,62)
	b.pressed.connect(callback)
	b.add_theme_font_size_override("font_size",22)
	b.add_theme_stylebox_override("hover",normal)
	b.add_theme_color_override("font_hover_color",GOLD)
	b.add_theme_stylebox_override("pressed",active)
	b.add_theme_color_override("font_pressed_color",NAVY)
	highlight(b,false)
	parent.add_child(b)
	return b

func highlight(b: Button, on: bool) -> void:
	b.add_theme_stylebox_override("normal",active if on else normal)
	b.add_theme_color_override("font_color",NAVY if on else LIGHT)

func select_view(index: int) -> void:
	view = index
	yaw = [.98,.75,.66,1.29][index]
	pitch = [.088,-.02,.23,.12][index]
	zoom = 1.
	for i in camera_buttons.size():
		highlight(camera_buttons[i],i==view)
	update_camera()

func toggle() -> void:
	playing = not playing
	playback.text = "Jeda" if playing else "Lanjut"

func jump(index: int) -> void:
	time = Angler.CUES[index] if playing else [.4,3.85,6.36,9.3,13.48][index]
	update_study()

func _process(dt: float) -> void:
	if playing:
		time = fposmod(time+minf(dt,.08),Angler.PERIOD)
		update_study()

func update_study() -> void:
	actor.pose(time)
	if actor.phase != last_phase:
		last_phase = actor.phase
		for i in actions.size():
			highlight(actions[i],i==last_phase)
	playhead.anchor_right = time/Angler.PERIOD
	update_camera()

func update_camera() -> void:
	var target := Vector3(0,.605,.27)
	var dist := 3.16
	if view==1:
		target = actor.parts.Head.position+Vector3(0,-.034,.04)
		dist = .78
	elif view==2:
		target = actor.parts.Rod.transform*Vector3(0,-.052,-.032)
		dist = .74
	elif view==3:
		var tip: Vector3 = actor.parts.Rod.transform*Angler.Grip.TIP
		target = Vector3(0,maxf(.76,tip.y*.5),maxf(.18,tip.z*.45))
		dist = maxf(3.75,2.40*target.y*2.)
	var aspect := get_viewport().get_visible_rect().size.aspect()
	dist *= maxf(1.,1.27/aspect)
	camera.position = target+Vector3(sin(yaw)*cos(pitch),sin(pitch),cos(yaw)*cos(pitch))*dist*zoom
	camera.look_at(target, Vector3.UP)

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion and e.button_mask&MOUSE_BUTTON_MASK_LEFT:
		orbit(e.relative)
	elif e is InputEventScreenDrag and not ProjectSettings.get_setting("input_devices/pointing/emulate_mouse_from_touch"):
		orbit(e.relative)
	elif e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_DOWN,MOUSE_BUTTON_WHEEL_UP]:
		zoom = clampf(zoom*(.91 if e.button_index==MOUSE_BUTTON_WHEEL_UP else 1.1),.76,1.55)
		update_camera()
	elif e is InputEventKey and e.pressed and not e.echo and e.keycode==KEY_SPACE:
		toggle()

func orbit(delta: Vector2) -> void:
	yaw -= .005*delta.x
	pitch = clampf(pitch+.004*delta.y,-.19,.64)
	update_camera()
