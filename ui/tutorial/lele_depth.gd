extends Control
const Depth = preload("res://systems/fishing/pond_depth.gd")
const Pond = preload("res://ui/tutorial/master_pond.gd")
var targets := [Vector2(0, 2), Vector2(-3, 7), Vector2(2, 12)]
var target_index := 0
var rig_length := 1.0
var measured := false
var feedback: Label
var diagram: Control
var slider: HSlider
var next_button: Button
var stage := 0
var title: Label
var measure: Button
var illustration: TextureRect
var demo_index := 0
var value_label: Label

func _ready() -> void:
	add_child(Pond.new())
	var panel := PanelContainer.new()
	add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var skin := StyleBoxFlat.new()
	skin.bg_color = Color(0.035,0.09,0.08,0.86)
	skin.corner_radius_top_left = 16
	skin.corner_radius_top_right = 16
	skin.corner_radius_bottom_left = 16
	skin.corner_radius_bottom_right = 16
	panel.add_theme_stylebox_override("panel",skin)
	var margin := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 24)
	panel.add_child(margin)
	var column := VBoxContainer.new()
	margin.add_child(column)
	title = Label.new()
	title.text = "Sekolah Lele"
	title.add_theme_font_size_override("font_size", 28)
	column.add_child(title)
	title.add_theme_color_override("font_color",Color("#fac057"))
	column.add_theme_constant_override("separation",12)
	feedback = Label.new()
	feedback.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(feedback)
	illustration = TextureRect.new()
	illustration.texture = preload("res://assets/lele.webp")
	illustration.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	illustration.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	illustration.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(illustration)
	diagram = Control.new()
	diagram.custom_minimum_size = Vector2(0, 160)
	diagram.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(diagram)
	diagram.draw.connect(draw_diagram)
	slider = HSlider.new()
	slider.min_value = 0.5
	slider.max_value = 2.5
	slider.step = 0.01
	slider.value = rig_length
	slider.custom_minimum_size.y = 44
	value_label = Label.new()
	value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	value_label.add_theme_font_size_override("font_size",24)
	column.add_child(value_label)
	column.add_child(slider)
	slider.value_changed.connect(adjust)
	var buttons := HBoxContainer.new()
	column.add_child(buttons)
	measure = Button.new()
	measure.text = "Ukur dengan pemberat"
	measure.custom_minimum_size.y = 48
	buttons.add_child(measure)
	measure.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	measure.pressed.connect(probe)
	next_button = Button.new()
	next_button.text = "Titik berikutnya"
	buttons.add_child(next_button)
	next_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	next_button.custom_minimum_size.y = 48
	next_button.pressed.connect(advance)
	var back := Button.new()
	back.text = "Kembali"
	buttons.add_child(back)
	back.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/tutorial/school_menu.tscn"))
	refresh()

func adjust(value: float) -> void:
	rig_length = value
	measured = false
	refresh()

func probe() -> void:
	measured = true
	refresh()

func advance() -> void:
	if stage < 3:
		stage += 1
		refresh()
		return
	if not measured or Depth.plumb_state(Depth.depth_at(targets[target_index]), rig_length) != "upright":
		return
	if target_index == targets.size() - 1:
		get_tree().set_meta("lele_rig_length", rig_length)
		get_tree().change_scene_to_file("res://scenes/tutorial/lele_practice.tscn")
		return
	target_index += 1
	measured = false
	refresh()

func refresh() -> void:
	illustration.visible = stage == 0
	diagram.visible = stage > 0
	slider.visible = stage == 3
	value_label.visible = stage == 3
	value_label.text = "Panjang setelan stopper: %.2f m" % rig_length
	measure.visible = stage == 3
	if stage < 3:
		title.text = ["1/4 · Kenali Lele", "2/4 · Rangkaian pancing", "3/4 · Demonstrasi kedalaman"][stage]
		feedback.text = ["Kak Bima: Lele sering mencari makanan dekat dasar. Kita belajar mengukur kolam agar umpan berada di area yang sesuai.", "Kak Bima: Stopper membatasi jarak kambangan ke kail. Pemberat ukur membantu menemukan dasar; lepaskan setelah mengukur.", "Kak Bima: Jika setelan terlalu pendek, pemberat menarik kambangan tenggelam. Jika terlalu panjang, senar kendur. Cari posisi tegak."][stage]
		next_button.disabled = false
		next_button.text = "Lanjut" if stage < 2 else "Mulai praktik"
		diagram.queue_redraw()
		return
	title.text = "4/4 · Praktik mengukur kedalaman"
	var state := Depth.plumb_state(Depth.depth_at(targets[target_index]), rig_length)
	var hint := "Geser stopper untuk mengubah panjang senar. Tekan Ukur dengan pemberat, lalu amati kambangan."
	if measured:
		match state:
			"submerged": hint = "Kambangan tenggelam. Panjangkan setelan."
			"slack": hint = "Senar kendur. Pendekkan setelan."
			"upright": hint = "Kambangan tegak. Kedalaman ditemukan."
	feedback.text = "Kak Bima · Titik %d/%d · Setelan %.2f m\n%s" % [target_index+1, targets.size(), rig_length, hint]
	next_button.disabled = not measured or state != "upright"
	next_button.text = "Selesai latihan ukur" if target_index == targets.size()-1 else "Titik berikutnya"
	diagram.queue_redraw()

func draw_diagram() -> void:
	var s := diagram.size
	var surface := s.y * .15
	var floor_y := s.y * .88
	var font := ThemeDB.fallback_font
	diagram.draw_rect(Rect2(Vector2.ZERO,s),Color("#18383d"))
	for i in range(24):
		var y := surface + (floor_y-surface)*float(i)/24.0
		diagram.draw_rect(Rect2(0,y,s.x,(floor_y-surface)/24.0+1),Color("#397d83").lerp(Color("#102e32"),float(i)/24.0))
	diagram.draw_rect(Rect2(0,floor_y,s.x,s.y-floor_y),Color("#554d36"))
	for i in range(22):
		var x := s.x*float(i)/22.0
		diagram.draw_circle(Vector2(x,floor_y+8+sin(float(i)*2.1)*5),7+float(i%4),Color("#77705a"))
	diagram.draw_line(Vector2(0,surface),Vector2(s.x,surface),Color("#a8d8d4"),2)
	if stage == 2:
		for i in range(3):
			var x := s.x*(float(i)+.5)/3.0
			var py := surface + (35.0 if i==0 else 0.0)
			draw_rig(Vector2(x,py),floor_y,i==2)
			diagram.draw_string(font,Vector2(x-s.x/6.0,floor_y+26),["Terlalu pendek","Tepat","Terlalu panjang"][i],HORIZONTAL_ALIGNMENT_CENTER,s.x/3.0,16,Color("#fac057") if i==1 else Color.WHITE)
		return
	var state := Depth.plumb_state(Depth.depth_at(targets[target_index]),rig_length)
	var p := Vector2(s.x*.43,surface)
	if stage == 3 and measured and state == "submerged":
		p.y += minf((floor_y-surface)*.65,(Depth.depth_at(targets[target_index])-rig_length)*(floor_y-surface)/2.2)
	var end_y := floor_y if measured or stage == 1 else minf(floor_y,surface+(floor_y-surface)*rig_length/Depth.depth_at(targets[target_index]))
	draw_rig(p,end_y,stage==3 and measured and state=="slack")
	diagram.draw_string(font,Vector2(p.x+35,p.y+10),"Kambangan",HORIZONTAL_ALIGNMENT_LEFT,-1,18,Color.WHITE)
	diagram.draw_string(font,Vector2(p.x+35,p.y+38),"Stopper",HORIZONTAL_ALIGNMENT_LEFT,-1,16,Color("#fac057"))
	diagram.draw_string(font,Vector2(p.x+35,end_y-24),"Pemberat ukur",HORIZONTAL_ALIGNMENT_LEFT,-1,16,Color.WHITE)
	diagram.draw_string(font,Vector2(p.x+35,end_y-5),"Kail",HORIZONTAL_ALIGNMENT_LEFT,-1,16,Color.WHITE)

func draw_rig(p: Vector2, end_y: float, slack: bool) -> void:
	var end := Vector2(p.x,end_y-6)
	if slack:
		diagram.draw_polyline(PackedVector2Array([p,Vector2(p.x+25,end_y-35),end]),Color("#d8e6df"),2)
		diagram.draw_rect(Rect2(p-Vector2(18,4),Vector2(36,8)),Color("#fac057"))
	else:
		diagram.draw_line(p,end,Color("#d8e6df"),2)
		diagram.draw_line(p-Vector2(0,20),p+Vector2(0,20),Color("#fac057"),7)
		diagram.draw_line(p-Vector2(0,20),p-Vector2(0,7),Color("#e76542"),7)
	diagram.draw_circle(p+Vector2(0,25),4,Color("#e7a849"))
	diagram.draw_circle(end-Vector2(0,12),7,Color("#a6a9a3"))
	diagram.draw_arc(end,6,0,PI*1.5,12,Color("#e1e4df"),2)
