extends Control
const FONT = preload("res://assets/Inter-Regular.ttf")
const BOLD = preload("res://assets/Inter-Bold.ttf")
const GOLD := Color("#fac057")
const WHITE := Color("#f5f7e8")
const BASE := Vector2(1280,720)
const BACK := Rect2(26,330,190,54)
const REPLAY := Rect2(26,394,190,54)
const NEXT := Rect2(26,458,252,56)
var game
var error_message := ""

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_STOP
	resized.connect(queue_redraw)

func factor() -> Vector2: return size/BASE

func panel(rect: Rect2, fill: Color) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color=fill
	style.border_color=Color(.86,.94,.82,.28)
	style.set_border_width_all(1)
	style.set_corner_radius_all(13)
	draw_style_box(style,rect)

func text_at(msg: String,pos: Vector2,px: int,color: Color=WHITE,bold: bool=false) -> void:
	draw_string(BOLD if bold else FONT,pos,msg,HORIZONTAL_ALIGNMENT_LEFT,-1,px,color)

func button(rect: Rect2,msg: String,enabled: bool,primary: bool=false) -> void:
	panel(rect,GOLD if primary and enabled else Color(.035,.08,.067,.94))
	text_at(msg,rect.position+Vector2(14,34),17,Color("#163126") if primary and enabled else (WHITE if enabled else Color("#83958a")),true)

func _draw() -> void:
	if not is_instance_valid(game): return
	draw_set_transform(Vector2.ZERO,0,factor())
	panel(Rect2(20,18,316,45),Color(.035,.08,.067,.90))
	text_at("GALATAMA  /  TIRTA DESA",Vector2(34,47),19,WHITE,true)
	panel(Rect2(980,18,280,45),Color(.035,.08,.067,.90))
	text_at("DEMONSTRASI OTOMATIS",Vector2(998,47),15,GOLD,true)
	var point: Vector2 = game.camera.unproject_position(game.sim.aim) / factor()
	draw_arc(point,19,0,TAU,32,GOLD,2.,true)
	draw_line(point+Vector2(-28,0),point+Vector2(-13,0),GOLD,2.)
	draw_line(point+Vector2(13,0),point+Vector2(28,0),GOLD,2.)
	panel(Rect2(20,76,316,218),Color(.025,.064,.051,.98))
	text_at("KAK BIMA · CONTOH LEMPAR",Vector2(34,106),15,GOLD,true)
	var step := "1. Bidik titik di air." if game.demo_time<1. else ("2. Tarik dan ayun joran." if game.demo_time<2.3 else ("3. Lepas; amati umpan." if not game.demo_done else "Pas! Umpan sudah jatuh."))
	text_at(step,Vector2(34,143),20,WHITE,true)
	text_at("Perhatikan joran, senar,",Vector2(34,180),16)
	text_at("dan kambangan yang bergerak.",Vector2(34,204),16)
	text_at("Tenaga lempar",Vector2(34,247),14,GOLD)
	draw_rect(Rect2(34,259,280,9),Color(.8,.9,.8,.2))
	draw_rect(Rect2(34,259,280*game.sim.power,9),GOLD)
	button(BACK,"KEMBALI",true)
	button(REPLAY,"ULANG CONTOH",true)
	button(NEXT,"COBA SENDIRI",game.demo_done,true)
	if not error_message.is_empty(): text_at(error_message,Vector2(26,540),14,GOLD)

func _gui_input(event: InputEvent) -> void:
	if not ((event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT) or (event is InputEventScreenTouch and event.pressed)): return
	var p: Vector2 = event.position/factor()
	if BACK.has_point(p): game.go_back()
	elif REPLAY.has_point(p): game.replay()
	elif NEXT.has_point(p): game.finish_demo()
	accept_event()

func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo: return
	if event.keycode==KEY_ESCAPE: game.go_back()
	elif event.keycode==KEY_R: game.replay()
	elif event.keycode in [KEY_ENTER,KEY_SPACE]: game.finish_demo()
