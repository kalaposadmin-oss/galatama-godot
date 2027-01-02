extends Control
## Sequential 3D introduction. No gameplay state or new gear unlocks.
const Pond = preload("res://ui/tutorial/master_pond.gd")
const BIMA_ATLAS = preload("res://assets/bima_atlas.webp")
const Angler = preload("res://scripts/arena/study/angler.gd")
const Tackle = preload("res://scripts/assets/fishing_tackle_factory.gd")
const Detail = preload("res://scripts/assets/fishing_tackle_detail_factory.gd")
const Progress = preload("res://systems/tutorial/tutorial_progress.gd")
const FONT = preload("res://assets/Inter-Regular.ttf")
const BOLD = preload("res://assets/Inter-Bold.ttf")
const GOLD := Color("#fac057")
const WHITE := Color("#f5f7e8")
const MUTED := Color("#b2c7b7")
const BASE := Vector2(1280,720)
const BACK := Rect2(32,26,150,52)
const PREV := Rect2(32,612,150,62)
const NEXT := Rect2(196,612,294,62)
const RESUME := Rect2(32,538,458,55)
const TOPICS := [
	["Kenalan dulu","Halo, aku Bima. Santai aja, kita belajar mancing nila dari dasar. Alatnya sudah aku siapkan. Nanti kamu coba lempar sendiri."],
	["Joran","Joran membantu mengarahkan dan meredam tarikan ikan. Untuk nila, pakai joran bawaan dulu. Belum perlu memilih ukuran."],
	["Reel","Reel menyimpan dan menggulung senar. Drag membiarkan senar keluar saat tarikan ikan kuat, supaya tidak putus."],
	["Senar","Senar menghubungkan joran ke rangkaian kail. Jaga agar tidak terlalu kendur atau terlalu tegang."],
	["Kambangan","Kambangan menunjukkan gerakan umpan di air. Kedutan kecil belum tentu ikan membawa umpan. Nanti kita belajar membacanya."],
	["Pemberat","Pemberat membantu umpan turun dan menjaga posisi rangkaian. Untuk kelas nila ini kedalamannya sudah disetel."],
	["Kail dan umpan","Umpan menarik ikan, kail menahan saat sentakan tepat. Ukuran kail dan umpan sudah dipilih untuk latihan nila."],
	["Serok","Serok membantu mengangkat ikan saat sudah dekat dan lelah. Jangan paksa mengangkat ikan hanya dengan senar."]
]
var stage := 0
var pond: Node3D
var model: Node3D
var mentor: Node3D
var pivot: Node3D
var progress: Progress
var elapsed := 0.
var navigating := false

func _ready() -> void:
	progress = Progress.new()
	pond = Pond.new()
	add_child(pond)
	mouse_filter = MOUSE_FILTER_STOP
	resized.connect(_layout_changed)
	select_stage(0)

func scale_factor() -> float: return maxf(.001,minf(size.x/BASE.x,size.y/BASE.y))
func origin() -> Vector2: return (size-BASE*scale_factor())*.5
func _layout_changed() -> void:
	place_model()
	queue_redraw()

func select_stage(index: int) -> void:
	stage = clampi(index,0,TOPICS.size()-1)
	if is_instance_valid(pivot):
		pivot.free()
	pivot = Node3D.new()
	pond.camera.add_child(pivot)
	model = Node3D.new()
	pivot.add_child(model)
	mentor = null
	elapsed = 0.
	if stage == 0:
		mentor = Angler.new()
		model.add_child(mentor)
		mentor.shared.set_shader_parameter("atlas",BIMA_ATLAS)
		mentor.rotation.y = -.55
		# The approved NPC mesh/texture is reused only for the mentor, not player.
		mentor.pose(.8)
		# Frame chest and face, without changing the approved neck geometry.
		model.position = Vector3(0,-.87,0)
		model.scale = Vector3.ONE*1.12
	else:
		var m := Tackle.make_materials()
		match stage:
			1: Tackle.make_rod(model,m)
			2: Tackle.make_reel(model,m)
			3:
				Detail.create_swivel(model,Vector3.ZERO,1.,m.metal)
				Tackle.cylinder_between(model,Vector3(0,.15,0),Vector3(0,.65,0),.009,.009,m.line)
				Tackle.cylinder_between(model,Vector3(0,-.15,0),Vector3(0,-.65,0),.004,.004,m.line)
			4: Detail.create_float(model,Vector3.ZERO,1.,0,m.float_base,m.float_red,m.float_yellow)
			5: Detail.create_sinker(model,Vector3.ZERO,1.,0,m.sinker,m.metal)
			6:
				Detail.create_hook(model,Vector3.ZERO,1.,0,m.metal)
				Detail.create_bait(model,Vector3(.075,-.15,0),.85,m.bait)
			7: Tackle.make_net(model,Vector3.ZERO,m)
		# Fit actual model bounds; no screenshots or replacement flat sprites.
		var bounds := AABB()
		var found := false
		for child in model.find_children("*","MeshInstance3D",true,false):
			var box: AABB = model.global_transform.affine_inverse()*child.global_transform*child.get_aabb()
			bounds = bounds.merge(box) if found else box
			found = true
		var factor := 1.52/maxf(.001,bounds.size.length())
		model.scale = Vector3.ONE*factor
		model.position = -bounds.get_center()*factor
	place_model()
	queue_redraw()

func place_model() -> void:
	if not is_instance_valid(pivot): return
	# Right-hand display composed in viewport proportions; consistent on phone and desktop.
	var center := origin()+Vector2(875,350)*scale_factor()
	var view := get_viewport().get_visible_rect().size
	if size.x > 0 and size.y > 0:
		center *= view/size
	var distance := 3.0 if stage == 0 else 2.55
	pivot.position = pond.camera.to_local(pond.camera.project_position(center,distance))
	if stage == 0: pivot.position.y -= .10

func _process(dt: float) -> void:
	elapsed += dt
	if is_instance_valid(mentor):
		mentor.pose(fposmod(elapsed,2.4))
	else:
		pivot.rotation.y = .25 + sin(elapsed*.8)*.42

func panel(rect: Rect2, fill: Color, border: Color = Color(.86,.94,.82,.25)) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color=fill
	style.border_color=border
	style.set_border_width_all(1)
	style.set_corner_radius_all(15)
	draw_style_box(style,rect)

func label(value: String, at: Vector2, px: int, color: Color=WHITE, bold: bool=false) -> void:
	draw_string(BOLD if bold else FONT,at,value,HORIZONTAL_ALIGNMENT_LEFT,-1,px,color)

func button(rect: Rect2,value: String,primary: bool=false) -> void:
	panel(rect,GOLD if primary else Color(.035,.08,.067,.91),GOLD if primary else Color(.86,.94,.82,.25))
	var px := 19
	var w := BOLD.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
	label(value,rect.get_center()+Vector2(-w*.5,px*.33),px,Color("#163126") if primary else WHITE,true)

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO,size),Color(.02,.055,.04,.17))
	draw_set_transform(origin(),0,Vector2.ONE*scale_factor())
	# A single content panel leaves the mentor/equipment in the real 3D view.
	panel(Rect2(20,101,486,587),Color(.025,.064,.051,.94))
	button(BACK,"KEMBALI")
	label("SEKOLAH MEMANCING  /  NILA",Vector2(32,139),14,GOLD,true)
	label("Kak Bima",Vector2(32,193),34,WHITE,true)
	label("Pengenalan  ·  %d dari %d" % [stage+1,TOPICS.size()],Vector2(32,224),17,MUTED)
	label(TOPICS[stage][0],Vector2(32,284),29,WHITE,true)
	var row := ""
	var y := 327
	for word in String(TOPICS[stage][1]).split(" "):
		var candidate := row+(" " if not row.is_empty() else "")+word
		if FONT.get_string_size(candidate,HORIZONTAL_ALIGNMENT_LEFT,-1,22).x>440 and not row.is_empty():
			label(row,Vector2(32,y),22,MUTED)
			y+=33
			row=word
		else: row=candidate
	label(row,Vector2(32,y),22,MUTED)
	if stage>0: button(PREV,"SEBELUM")
	button(NEXT,"LIHAT CONTOH" if stage==TOPICS.size()-1 else "LANJUT",true)
	if progress != null and progress.snapshot("nila").missions.has("introduction"):
		button(RESUME,"LANGSUNG PRAKTIK")
	label("Perlengkapan kelas Nila sudah siap",Vector2(32,509),15,GOLD)
	var strip := Rect2(562,26,678,52)
	panel(strip,Color(.035,.08,.067,.82))
	label("Model 3D  ·  "+String(TOPICS[stage][0]),Vector2(580,59),18,WHITE,true)

func go(path: String) -> void:
	if navigating: return
	navigating = true
	get_tree().change_scene_to_file(path)

func advance() -> void:
	if stage < TOPICS.size()-1: select_stage(stage+1)
	else: go("res://scenes/tutorial/nila_cast_demo.tscn")

func _gui_input(event: InputEvent) -> void:
	if not ((event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT) or (event is InputEventScreenTouch and event.pressed)): return
	var p: Vector2 = (event.position-origin())/scale_factor()
	if BACK.has_point(p): go("res://scenes/tutorial/school_menu.tscn")
	elif PREV.has_point(p) and stage>0: select_stage(stage-1)
	elif NEXT.has_point(p): advance()
	elif RESUME.has_point(p) and progress.snapshot("nila").missions.has("introduction"): go("res://scenes/tutorial/nila_guided.tscn")
	accept_event()

func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo: return
	if event.keycode==KEY_ESCAPE: go("res://scenes/tutorial/school_menu.tscn")
	elif event.keycode in [KEY_ENTER,KEY_SPACE,KEY_RIGHT]: advance()
	elif event.keycode==KEY_LEFT and stage>0: select_stage(stage-1)
