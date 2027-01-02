extends Control

signal start_requested
signal school_requested

const REGULAR = preload("res://assets/Inter-Regular.ttf")
const BOLD = preload("res://assets/Inter-Bold.ttf")
const LOGO = preload("res://assets/Montserrat-BoldItalic.ttf")
const WHITE := Color(0.96, 0.97, 0.91)
const MUTED := Color(0.70, 0.79, 0.73)
const GOLD := Color(0.98, 0.75, 0.34)
const DARK := Color(0.018, 0.045, 0.037, 0.90)
const START_RECT := Rect2(58, 493, 392, 56)
const GUIDE_RECT := Rect2(58, 563, 392, 54)

const SCHOOL_RECT := Rect2(58, 411, 392, 68)

var school_available := false
var guide_open := false

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_STOP
	resized.connect(queue_redraw)

func draw_panel(rect: Rect2, fill: Color, border: Color = Color(0.84, 0.93, 0.82, 0.18), radius: int = 16) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(radius)
	draw_style_box(style, rect)

func draw_text(label: String, point: Vector2, px: int, color: Color = WHITE, bold: bool = false) -> void:
	draw_string(BOLD if bold else REGULAR, point, label, HORIZONTAL_ALIGNMENT_LEFT, -1.0, px, color)

func draw_center(label: String, center_x: float, baseline_y: float, px: int, color: Color = WHITE, bold: bool = false) -> void:
	var font: Font = BOLD if bold else REGULAR
	var width := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1.0, px).x
	draw_string(font, Vector2(center_x - width * 0.5, baseline_y), label, HORIZONTAL_ALIGNMENT_LEFT, -1.0, px, color)

func ui_scale() -> float:
	return maxf(.001,minf(size.x/1280.,size.y/720.))

func ui_origin() -> Vector2:
	return (size-Vector2(1280,720)*ui_scale())*.5

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO,size),Color(.005,.018,.017,.18))
	draw_set_transform(ui_origin(),0.,Vector2.ONE*ui_scale())
	draw_rect(Rect2(0, 0, 1280, 720), Color(0.005, 0.018, 0.017, 0.18))
	draw_panel(Rect2(30, 24, 466, 672), Color(0.018, 0.052, 0.043, 0.90), Color(0.87, 0.93, 0.79, 0.23), 22)

	# Brand and short invitation.
	draw_text("GALATAMA", Vector2(58, 106), 46, WHITE, true)
	draw_text("TIRTA DESA", Vector2(60, 132), 13, GOLD, true)
	draw_text("Mancing di Tirta Desa", Vector2(60, 184), 27, WHITE, true)
	draw_text("Pelajari teknik, baca kambangan,", Vector2(60, 218), 16, MUTED)
	draw_text("dan rasakan tarikan ikan.", Vector2(60, 242), 16, MUTED)

	# Current scope is visible so this prototype doesn't promise locked content.
	draw_panel(Rect2(58, 278, 392, 89), Color(0.12, 0.20, 0.15, 0.66), Color(0.88, 0.93, 0.80, 0.15), 13)
	draw_text("MULAI BERMAIN", Vector2(76, 305), 12, GOLD, true)
	draw_text("Kompetisi Galatama", Vector2(76, 332), 15, WHITE, true)
	draw_text("Belum tersedia · sekolah sudah dibuka", Vector2(76, 353), 13, MUTED)

	if school_available:
		draw_panel(SCHOOL_RECT, GOLD, Color(1.0,.88,.54),14)
		draw_center("SEKOLAH MEMANCING", SCHOOL_RECT.get_center().x, 454, 19, Color(.08,.12,.085), true)
	draw_panel(START_RECT, GOLD if not school_available else Color(.11,.17,.14,.9), Color(.85,.92,.82,.25),13)
	draw_center("LATIHAN BEBAS", START_RECT.get_center().x,529,17,Color(.08,.12,.085) if not school_available else WHITE,true)
	draw_panel(GUIDE_RECT, Color(.11,.17,.14,.86),Color(.85,.92,.82,.25),13)
	draw_center("CARA BERMAIN", GUIDE_RECT.get_center().x,596,16,WHITE,true)

	draw_text("DEVELOPMENT  ·  SEKOLAH", Vector2(60, 639), 12, Color(0.76, 0.84, 0.76), true)
	draw_text("Mode latihan  ·  kontrol sentuh dan mouse", Vector2(60, 665), 12, MUTED)

	# Small arena status marker stays on the right over the active 3D scene.
	draw_panel(Rect2(1034, 28, 214, 46), Color(0.018, 0.05, 0.043, 0.78), Color(0.87, 0.93, 0.81, 0.21), 14)
	draw_circle(Vector2(1057, 51), 5, Color(0.61, 0.88, 0.51))
	draw_text("KOLAM LATIHAN", Vector2(1072, 56), 13, WHITE, true)

	if guide_open:
		draw_rect(Rect2(0, 0, 1280, 720), Color(0.006, 0.018, 0.015, 0.72))
		draw_panel(Rect2(250, 90, 780, 540), Color(0.024, 0.068, 0.055, 0.98), Color(0.92, 0.78, 0.42, 0.74), 22)
		draw_text("PANDUAN MEMANCING", Vector2(292, 143), 25, WHITE, true)
		draw_text("Satu putaran lengkap di kolam latihan", Vector2(292, 172), 15, MUTED)
		var steps := [
			["01", "Arahkan", "Sentuh titik di air atau gerakkan joystick kiri."],
			["02", "Lempar", "Tarik tombol ayun, arahkan ke depan, lalu lepaskan."],
			["03", "Amati", "Baca kambangan di jendela pembesar. Kedutan kecil belum tentu makan."],
			["04", "Sentak", "Tekan SENTAK saat tarikan menetap dan tandanya muncul."],
			["05", "Lawan dan serok", "Jaga tegangan. Lepas reel saat drag melepas senar; serok saat ikan dekat."],
		]
		for i in range(steps.size()):
			var y := 220.0 + float(i) * 68.0
			draw_panel(Rect2(292, y - 28.0, 696, 56), Color(0.10, 0.16, 0.13, 0.65), Color(0.86, 0.93, 0.80, 0.13), 11)
			draw_text(steps[i][0], Vector2(310, y + 6.0), 13, GOLD, true)
			draw_text(steps[i][1], Vector2(352, y + 1.0), 15, WHITE, true)
			draw_text(steps[i][2], Vector2(495, y + 1.0), 13, MUTED)
		draw_panel(Rect2(833, 112, 155, 42), Color(0.14, 0.21, 0.16), Color(0.86, 0.93, 0.80, 0.20), 11)
		draw_center("TUTUP  ·  ESC", 910, 139, 12, WHITE, true)

func _gui_input(event: InputEvent) -> void:
	var point := Vector2.ZERO
	var pressed := false
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		point = event.position
		pressed = true
	elif event is InputEventScreenTouch and event.pressed:
		point = event.position
		pressed = true
	if not pressed:
		return
	var ui := (point-ui_origin())/ui_scale()
	if guide_open:
		if Rect2(833, 112, 155, 42).has_point(ui) or not Rect2(250, 90, 780, 540).has_point(ui):
			guide_open = false
			queue_redraw()
		accept_event()
		return
	if START_RECT.has_point(ui):
		start_requested.emit()
		accept_event()
	elif school_available and SCHOOL_RECT.has_point(ui):
		school_requested.emit()
		accept_event()
	elif GUIDE_RECT.has_point(ui):
		guide_open = true
		queue_redraw()
		accept_event()

func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.keycode == KEY_ESCAPE and guide_open:
		guide_open = false
		queue_redraw()
		get_viewport().set_input_as_handled()
	elif event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER or event.keycode == KEY_SPACE:
		if not guide_open:
			if school_available:
				school_requested.emit()
			else:
				start_requested.emit()
			get_viewport().set_input_as_handled()
