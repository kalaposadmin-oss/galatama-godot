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

func _ready() -> void:
	add_child(Pond.new())
	var panel := PanelContainer.new()
	add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var margin := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 24)
	panel.add_child(margin)
	var column := VBoxContainer.new()
	margin.add_child(column)
	var title := Label.new()
	title.text = "Sekolah Lele · Ukur kedalaman"
	title.add_theme_font_size_override("font_size", 28)
	column.add_child(title)
	feedback = Label.new()
	feedback.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(feedback)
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
	column.add_child(slider)
	slider.value_changed.connect(adjust)
	var buttons := HBoxContainer.new()
	column.add_child(buttons)
	var measure := Button.new()
	measure.text = "Ukur dengan pemberat"
	measure.custom_minimum_size.y = 48
	buttons.add_child(measure)
	measure.pressed.connect(probe)
	next_button = Button.new()
	next_button.text = "Titik berikutnya"
	buttons.add_child(next_button)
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
	var state := Depth.plumb_state(Depth.depth_at(targets[target_index]), rig_length)
	var hint := "Atur stopper, lalu ukur."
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
	diagram.draw_rect(Rect2(Vector2.ZERO,s),Color("#28565b"))
	var surface := s.y * 0.2
	diagram.draw_line(Vector2(0,surface),Vector2(s.x,surface),Color("#a8d8d4"),2)
	if not measured:
		return
	var state := Depth.plumb_state(Depth.depth_at(targets[target_index]),rig_length)
	var p := Vector2(s.x*0.5,surface)
	if state == "submerged":
		p.y += s.y*0.25
	if state == "slack":
		diagram.draw_rect(Rect2(p-Vector2(22,4),Vector2(44,8)),Color("#fac057"))
	else:
		diagram.draw_rect(Rect2(p-Vector2(4,22),Vector2(8,44)),Color("#fac057"))
		diagram.draw_rect(Rect2(p-Vector2(4,22),Vector2(8,14)),Color("#e76542"))
