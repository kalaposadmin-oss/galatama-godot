extends Control
## Single layout transform for drawing and pointer hit testing on any landscape ratio.
const Pond = preload("res://ui/tutorial/master_pond.gd")
const Catalog = preload("res://systems/tutorial/tutorial_catalog.gd")
const Progress = preload("res://systems/tutorial/tutorial_progress.gd")
const FONT = preload("res://assets/Inter-Regular.ttf")
const BOLD = preload("res://assets/Inter-Bold.ttf")
const GOLD := Color("#fac057")
const WHITE := Color("#f5f7e8")
const MUTED := Color("#b2c7b7")
const BACK := Rect2(42, 30, 152, 50)
const CARDS := [Rect2(42, 170, 384, 454), Rect2(448, 170, 384, 454), Rect2(854, 170, 384, 454)]
const BASE := Vector2(1280, 720)
const STATUS := {"locked":"TERKUNCI", "available":"BELUM DIMULAI", "started":"SEDANG BELAJAR", "completed":"SELESAI"}
var progress: Progress
var textures: Array[Texture2D] = []
var selected := 0
var message := ""
var navigating := false

func _ready() -> void:
	if progress == null: progress = Progress.new()
	add_child(Pond.new())
	for lesson in Catalog.LESSONS:
		textures.append(load(lesson.art_path) as Texture2D)
	if progress.load_error != OK:
		message = "Progres tidak dapat dibaca. File lama dipertahankan; gunakan latihan bebas."
	mouse_filter = MOUSE_FILTER_STOP
	resized.connect(queue_redraw)
	queue_redraw()

func scale_factor() -> float:
	return maxf(0.001, minf(size.x / BASE.x, size.y / BASE.y))

func origin() -> Vector2:
	return (size - BASE * scale_factor()) * 0.5

func screen_point(point: Vector2) -> Vector2:
	return origin() + point * scale_factor()

func button_rect(index: int) -> Rect2:
	var r: Rect2 = CARDS[index]
	return Rect2(r.position + Vector2(20, 380), Vector2(r.size.x - 40, 54))

func replay_button_rect() -> Rect2:
	var r := button_rect(0)
	return Rect2(r.position+Vector2(126,0),Vector2(r.size.x-126,r.size.y))

func panel(rect: Rect2, fill: Color, border: Color, radius: int = 14) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(radius)
	draw_style_box(style, rect)

func text_at(value: String, at: Vector2, px: int, color: Color = WHITE, bold: bool = false) -> void:
	draw_string(BOLD if bold else FONT, at, value, HORIZONTAL_ALIGNMENT_LEFT, -1, px, color)

func center(value: String, rect: Rect2, px: int, color: Color, bold: bool = true) -> void:
	var f: Font = BOLD if bold else FONT
	var w := f.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	text_at(value, Vector2(rect.get_center().x-w/2, rect.get_center().y+px*0.32), px, color, bold)

func wrap_text(value: String, at: Vector2, width: float, px: int) -> void:
	var line := ""
	var y := at.y
	for word in value.split(" "):
		var candidate := word if line.is_empty() else line + " " + word
		if FONT.get_string_size(candidate, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x > width and not line.is_empty():
			text_at(line, Vector2(at.x,y), px, MUTED)
			y += px + 5
			line = word
		else:
			line = candidate
	if not line.is_empty(): text_at(line, Vector2(at.x,y), px, MUTED)

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(.02,.055,.04,.48))
	draw_set_transform(origin(), 0, Vector2.ONE*scale_factor())
	panel(BACK, Color("#1c392e"), Color("#55705f"))
	center("KEMBALI", BACK, 16, WHITE)
	text_at("GALATAMA  /  TIRTA DESA", Vector2(42, 117), 14, GOLD, true)
	text_at("Sekolah Memancing", Vector2(42, 151), 34, WHITE, true)
	text_at("Progres hanya sesi ini · jangan tutup halaman" if progress.is_session_only() else "Belajar bertahap · progres tersimpan di perangkat ini", Vector2(716, 144), 17, MUTED)
	for i in Catalog.LESSONS.size():
		var lesson = Catalog.LESSONS[i]
		var rect: Rect2 = CARDS[i]
		var pos := rect.position
		var state := progress.status(lesson.id)
		var entry := progress.snapshot(lesson.id)
		var locked := state == "locked"
		panel(rect, Color(.035,.08,.067,.94), GOLD if i == selected else Color("#426452"), 20)
		text_at("%02d  /  %s" % [i+1, STATUS[state]], pos+Vector2(20,33), 16, MUTED if locked else GOLD, true)
		var image_rect := Rect2(pos+Vector2(20,51), Vector2(344,156))
		panel(image_rect, Color(.05,.12,.10,.92), Color("#3d5b49"), 10)
		# Match the water tone across all species, preserving approved source art.
		var nila_tex := textures[0]
		if nila_tex != null:
			var dim := nila_tex.get_size()
			draw_texture_rect_region(nila_tex,image_rect.grow(-4),Rect2(Vector2(0,dim.y*.90),Vector2(dim.x,dim.y*.095)),Color(.65,.65,.65) if locked else Color.WHITE)
		var tex := textures[i]
		if tex != null:
			var factor := minf(332.0/tex.get_width(), 146.0/tex.get_height())
			var image_size := tex.get_size()*factor
			draw_texture_rect(tex, Rect2(image_rect.get_center()-image_size/2,image_size), false, Color(0.65,0.65,0.65) if locked else Color.WHITE)
		text_at(lesson.title, pos+Vector2(20,244), 30, WHITE, true)
		text_at(lesson.subtitle, pos+Vector2(20,273), 20, GOLD, true)
		wrap_text(lesson.description, pos+Vector2(20,301), 344, 18)
		var detail := ""
		if locked:
			detail = "Selesaikan " + Catalog.find(lesson.prerequisite).title + " untuk membuka."
		elif lesson.id == "nila":
			detail = "%d/6 materi · %d tangkapan" % [entry.missions.size(), int(entry.practice_catches)]
		else:
			detail = "Latihan ukur kedalaman · prototipe" if lesson.id == "lele" else "Materi lengkap sedang disiapkan."
		text_at(detail, pos+Vector2(20,366), 15, MUTED)
		var enabled: bool = not locked and lesson.id in ["nila", "lele"] and progress.load_error == OK
		var button := button_rect(i)
		if enabled and lesson.id == "nila" and entry.completed:
			var guide := Rect2(button.position,Vector2(118,button.size.y))
			panel(guide,Color("#294437"),Color("#4a6355"),11)
			center("PANDUAN",guide,16,WHITE)
			var replay := replay_button_rect()
			panel(replay,GOLD,GOLD,11)
			center("ULANG TANTANGAN",replay,16,Color("#163126"))
			continue
		panel(button, GOLD if enabled else Color("#294437"), GOLD if enabled else Color("#4a6355"), 11)
		var label := "TERKUNCI" if locked else ("BELUM TERSEDIA" if not enabled else ("ULANG PANDUAN" if entry.completed else "LANJUT BELAJAR" if entry.started else "MULAI BELAJAR"))
		if enabled and lesson.id == "lele": label = "LATIHAN KEDALAMAN"
		center(label, button, 20, Color("#163126") if enabled else MUTED)
	text_at("Nila: panduan langsung, latihan terbimbing, lalu tantangan lima ikan.", Vector2(42,664), 15, MUTED)
	if not message.is_empty(): text_at(message, Vector2(42,695), 15, GOLD, true)

func activate(index: int) -> void:
	if navigating: return
	selected = index
	var lesson = Catalog.LESSONS[index]
	if not progress.is_unlocked(lesson.id) or lesson.id not in ["nila", "lele"] or progress.load_error != OK:
		queue_redraw()
		return
	if lesson.id == "lele":
		navigating = true
		get_tree().change_scene_to_file("res://scenes/tutorial/lele_depth.tscn")
		return
	var err := progress.begin(lesson.id)
	if err != OK:
		message = "Progres gagal disimpan: " + error_string(err)
		queue_redraw()
		return
	navigating = true
	var saved := progress.snapshot(lesson.id)
	var resume: bool = saved.missions.size() == 6 and not saved.completed
	get_tree().change_scene_to_file("res://scenes/tutorial/nila_guided.tscn" if resume else "res://scenes/tutorial/nila_intro.tscn")

func replay_challenge() -> void:
	if navigating or not progress.snapshot("nila").completed or progress.load_error != OK: return
	navigating = true
	get_tree().change_scene_to_file("res://scenes/tutorial/nila_challenge_replay.tscn")

func go_back() -> void:
	if navigating: return
	navigating = true
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

func _gui_input(event: InputEvent) -> void:
	if not ((event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT) or (event is InputEventScreenTouch and event.pressed)):
		return
	var p: Vector2 = (event.position-origin())/scale_factor()
	if BACK.has_point(p): go_back()
	elif progress.snapshot("nila").completed and replay_button_rect().has_point(p): replay_challenge()
	else:
		for i in CARDS.size():
			if CARDS[i].has_point(p): activate(i)
	accept_event()

func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo: return
	match event.keycode:
		KEY_ESCAPE: go_back()
		KEY_LEFT: selected = maxi(0,selected-1); queue_redraw()
		KEY_RIGHT: selected = mini(CARDS.size()-1,selected+1); queue_redraw()
		KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
			if selected==0 and progress.snapshot("nila").completed: replay_challenge()
			else: activate(selected)
		_: return
	get_viewport().set_input_as_handled()
