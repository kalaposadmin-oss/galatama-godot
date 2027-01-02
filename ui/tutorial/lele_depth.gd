extends "res://ui/tutorial/nila_intro.gd"
## Uses the Nila master introduction, including its mentor, 3D camera,
## typography, buttons and common layout transform. Depth rules remain in Depth.
const Depth = preload("res://systems/fishing/pond_depth.gd")
const FishActor = preload("res://scripts/assets/fish_species_actor.gd")
const LELE_TOPICS := [
	["Kenalan dengan Lele", "Halo, aku Bima. Kamu sudah bisa mancing nila. Sekarang kita belajar mencari dasar kolam, karena lele sering mencari makanan di dekat dasar."],
	["Kenali ikan", "Lele punya sungut untuk mencari makanan. Umpan yang terlalu jauh dari dasar bisa kurang menarik. Kita ukur dulu, bukan asal lempar."],
	["Rangkaian pancing", "Stopper menentukan jarak kambangan ke kail. Geser stopper menjauh dari kail untuk memperpanjang setelan. Pemberat ukur dipasang sementara di kail."],
	["Baca kambangan", "Dengan pemberat ukur yang cukup berat, kambangan tenggelam jika setelan pendek. Jika terlalu panjang, kambangan rebah atau senar kendur. Cari posisi tegak."],
	["Coba ukur sendiri", "Geser stopper atau tekan +/−. Amati perubahan senar, lalu tekan UKUR untuk memastikan. Cari kambangan tegak di tiga titik kolam."]
]
const CHART := Rect2(526,101,722,497)
const TRACK := Rect2(585,623,464,44)
const MINUS := Rect2(526,612,48,62)
const PLUS := Rect2(1060,612,48,62)
const PROBE := Rect2(1120,612,128,62)
var targets := [Vector2(0,2),Vector2(-3,7),Vector2(2,12)]
var target_index := 0
var rig_length := 1.0
var measured := false
var dragging := false
var touch_index := -1
var mouse_dragging := false
var demo_case := 0
var demo_time := 0.0
const PROBE_DURATION := .72
var probe_progress := 1.0

func select_stage(index: int) -> void:
	index = clampi(index,0,LELE_TOPICS.size()-1)
	if index == 0:
		super.select_stage(0)
		return
	stage = index
	if is_instance_valid(pivot):
		pivot.free()
	pivot = null
	model = null
	mentor = null
	elapsed = 0.0
	demo_time = 0.0
	demo_case = 0
	if stage < 3:
		pivot = Node3D.new()
		pond.camera.add_child(pivot)
		model = Node3D.new()
		pivot.add_child(model)
		if stage == 1:
			var fish := FishActor.new()
			model.add_child(fish)
			fish.configure("Lele")
		else:
			var m := Tackle.make_materials()
			# Actual approved tackle models, enlarged as an instructional close-up.
			Detail.create_float(model,Vector3(0,.32,0),.78,0,m.float_base,m.float_red,m.float_yellow)
			Tackle.cylinder_between(model,Vector3(0,.96,0),Vector3(0,-.92,0),.003,.003,m.line,8)
			Tackle.sphere(model,Vector3(0,.79,0),Vector3(.035,.06,.035),m.float_yellow,12)
			Detail.create_sinker(model,Vector3(0,-.58,0),.85,1,m.sinker,m.metal)
			Detail.create_hook(model,Vector3(0,-.78,0),.65,0,m.metal)
		place_model()
	queue_redraw()

func _process(dt: float) -> void:
	if stage < 3:
		super._process(dt)
	elif stage == 3:
		demo_time += dt
		if demo_time >= 2.4:
			demo_time = 0.0
			demo_case = (demo_case+1)%3
		queue_redraw()
	elif stage == 4 and probe_progress < 1.0:
		probe_progress = minf(1.0,probe_progress+dt/PROBE_DURATION)
		queue_redraw()

func adjust(value: float) -> void:
	rig_length = clampf(snappedf(value,.01),.5,2.5)
	measured = false
	probe_progress = 1.0
	queue_redraw()

func probe() -> void:
	if stage != 4: return
	measured = true
	probe_progress = 0.0
	queue_redraw()

func result_state() -> String:
	return Depth.plumb_state(Depth.depth_at(targets[target_index]),rig_length)

func can_advance() -> bool:
	return stage != 4 or (measured and probe_progress >= 1.0 and result_state()=="upright")

func advance() -> void:
	if navigating: return
	if stage < 4:
		select_stage(stage+1)
	elif can_advance():
		if target_index == targets.size()-1:
			get_tree().set_meta("lele_rig_length",rig_length)
			go("res://scenes/tutorial/lele_practice.tscn")
		else:
			target_index += 1
			measured = false
			queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO,size),Color(.02,.055,.04,.17))
	draw_set_transform(origin(),0,Vector2.ONE*scale_factor())
	panel(Rect2(20,101,486,587),Color(.025,.064,.051,.94))
	button(BACK,"KEMBALI")
	label("SEKOLAH MEMANCING  /  LELE",Vector2(32,139),14,GOLD,true)
	label("Kak Bima",Vector2(32,193),34,WHITE,true)
	label("Pengenalan  ·  %d dari %d" % [stage+1,LELE_TOPICS.size()],Vector2(32,224),17,MUTED)
	label(LELE_TOPICS[stage][0],Vector2(32,284),29,WHITE,true)
	wrapped(LELE_TOPICS[stage][1],Vector2(32,327),440,22)
	if stage==4:
		var hint := "Target: ukur titik %d dari %d." % [target_index+1,targets.size()]
		if measured and probe_progress < 1.0:
			hint = "Pemberat turun menuju dasar..."
		elif measured:
			match result_state():
				"submerged": hint = "Tenggelam. Panjangkan setelan."
				"slack": hint = "Senar kendur. Pendekkan setelan."
				"upright": hint = "Tepat! Kedalaman sudah ditemukan."
		wrapped(hint,Vector2(32,510),440,19,GOLD)
	else:
		label("Teknik kedalaman · kelas Lele",Vector2(32,509),15,GOLD)
	if stage>0: button(PREV,"SEBELUM")
	var next_label := "LANJUT"
	if stage==3: next_label = "COBA SENDIRI"
	if stage==4: next_label = "MULAI MANCING" if target_index==targets.size()-1 else "TITIK BERIKUTNYA"
	if can_advance(): button(NEXT,next_label,true)
	else:
		panel(NEXT,Color("#294437"),Color("#426452"))
		label("UKUR HINGGA TEPAT",NEXT.position+Vector2(39,39),18,MUTED,true)
	panel(Rect2(526,26,722,52),Color(.035,.08,.067,.82))
	label(("Model 3D  ·  "+LELE_TOPICS[stage][0]) if stage<3 else "Simulasi penampang kolam",Vector2(544,59),18,WHITE,true)
	if stage==2:
		panel(Rect2(1000,248,235,188),Color(.035,.08,.067,.88))
		for i in 4:
			label(["Stopper","Kambangan","Pemberat ukur","Kail"][i],Vector2(1018,278+i*43),18,GOLD if i==0 else WHITE,true)
	if stage>=3: draw_depth()

func wrapped(value: String, at: Vector2, width: float, px: int, ink: Color=MUTED) -> void:
	var row := ""
	var y := at.y
	for word in value.split(" "):
		var candidate := row+(" " if not row.is_empty() else "")+word
		if FONT.get_string_size(candidate,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>width and not row.is_empty():
			label(row,Vector2(at.x,y),px,ink)
			y+=px+10
			row=word
		else: row=candidate
	label(row,Vector2(at.x,y),px,ink)

func draw_depth() -> void:
	panel(CHART,Color(.035,.08,.067,.96))
	var water := CHART.grow(-16)
	water.position.y += 62
	water.size.y -= 110
	var surface := water.position.y+42
	var bottom := water.end.y-39
	label("Permukaan air",Vector2(water.position.x,surface-10),15,MUTED)
	# A lightweight instructional cross-section; not a second gameplay scene.
	for i in 24:
		var y := surface+(bottom-surface)*i/24.0
		draw_rect(Rect2(water.position.x,y,water.size.x,(bottom-surface)/24.0+1),Color("#39756d").lerp(Color("#112e2a"),float(i)/24))
	draw_rect(Rect2(water.position.x,bottom,water.size.x,35),Color("#544e37"))
	for i in 34:
		var x := water.position.x+(i+.5)*water.size.x/34.
		draw_circle(Vector2(x,bottom+8+sin(float(i)*2.1)*4),4+float(i%5),Color("#746b50"))
	draw_line(Vector2(water.position.x,surface),Vector2(water.end.x,surface),Color("#9bc7bb"),2,true)
	label("Dasar kolam",Vector2(water.position.x+8,bottom+26),15,WHITE)
	if stage==3:
		label("Tiga kemungkinan hasil pengukuran",Vector2(water.position.x,CHART.position.y+44),21,WHITE,true)
		for i in 3:
			var x := water.position.x+water.size.x*(i+.5)/3.0
			var len := [1.05,1.6,2.1][i] as float
			var state := Depth.plumb_state(1.6,len)
			var emphasis := i==demo_case
			draw_rig(x,surface,bottom,1.6,len,state,emphasis)
			label(["Terlalu pendek","Tepat","Terlalu panjang"][i],Vector2(x-83,bottom+64),17,GOLD if emphasis else MUTED,true)
		return
	var depth := Depth.depth_at(targets[target_index])
	label("Titik %d/3   ·   Setelan %.2f m" % [target_index+1,rig_length],Vector2(water.position.x,CHART.position.y+44),21,WHITE,true)
	draw_rig(water.get_center().x,surface,bottom,depth,rig_length,result_state(),true,probe_progress)
	label("Pemberat ukur",Vector2(water.get_center().x+38,lerpf(surface,bottom-14,smoothstep(0.0,1.0,probe_progress))),15,WHITE)
	label("Geser stopper",Vector2(TRACK.position.x,TRACK.position.y-12),15,GOLD,true)
	draw_line(Vector2(TRACK.position.x,TRACK.get_center().y),Vector2(TRACK.end.x,TRACK.get_center().y),Color("#4d695b"),8,true)
	var knob := Vector2(TRACK.position.x+TRACK.size.x*(rig_length-.5)/2.,TRACK.get_center().y)
	draw_line(Vector2(TRACK.position.x,knob.y),knob,GOLD,8,true)
	draw_circle(knob,15,GOLD,true)
	button(MINUS,"−")
	button(PLUS,"+")
	button(PROBE,"UKUR",true)

# Illustrate extra leader length as a rounded bow,
# not pushed through the pond floor. Animation changes pose, not depth rules.
func rig_pose(x: float, surface: float, bottom: float, depth: float, length: float, progress: float = 1.0) -> Dictionary:
	var meters := (bottom-surface)/depth
	var t := smoothstep(0.0,1.0,progress)
	var slack := maxf(0.0,length-depth)
	var float_y := surface + maxf(0.0,depth-length)*meters*t
	var weight_y := lerpf(surface+12,bottom-6.0,t)
	var p := Vector2(x,float_y)
	var w := Vector2(x,weight_y)
	var angle := smoothstep(.03,.65,slack)*PI*.48*t
	var axis := Vector2(sin(angle),-cos(angle))
	var bow := Depth.curve_bow(p.distance_to(w),slack*meters)*t
	var points := PackedVector2Array()
	for i in range(25):
		var u := float(i)/24.0
		var q := p.lerp(w,u)
		q.x += sin(PI*u)*bow
		q.y = minf(q.y,bottom-6.0)
		points.append(q)
	return {"points":points,"float":p,"weight":w,"axis":axis,"slack":slack,"angle":angle}

func draw_rig(x: float, surface: float, bottom: float, depth: float, length: float, _state: String, emphasis: bool, progress: float=1.0) -> void:
	var pose := rig_pose(x,surface,bottom,depth,length,progress)
	var p: Vector2 = pose.float
	var w: Vector2 = pose.weight
	var axis: Vector2 = pose.axis
	var tint := WHITE if emphasis else MUTED
	draw_polyline(pose.points,tint,2,true)
	draw_line(p-axis*17,p+axis*23,Color("#ece0a3"),8,true)
	draw_line(p+axis*7,p+axis*23,Color("#e76846"),7,true)
	draw_circle(p+axis*28,4,GOLD,true)
	draw_circle(w-Vector2(0,10),7,Color("#acb4aa"),true)
	draw_arc(w,5,0,PI*1.5,16,tint,2,true)

func track_position(p: Vector2) -> void:
	adjust(.5+2.*clampf((p.x-TRACK.position.x)/TRACK.size.x,0,1))

func press_at(p: Vector2) -> void:
	if BACK.has_point(p): go("res://scenes/tutorial/school_menu.tscn")
	elif PREV.has_point(p) and stage>0: select_stage(stage-1)
	elif NEXT.has_point(p): advance()
	elif stage==4:
		if MINUS.has_point(p): adjust(rig_length-.05)
		elif PLUS.has_point(p): adjust(rig_length+.05)
		elif PROBE.has_point(p): probe()

func _gui_input(event: InputEvent) -> void:
	var p: Vector2
	if event is InputEventScreenTouch:
		p = (event.position-origin())/scale_factor()
		if event.pressed:
			if stage==4 and TRACK.has_point(p) and not dragging:
				dragging=true
				touch_index=event.index
				track_position(p)
			elif not dragging: press_at(p)
		elif touch_index==event.index:
			dragging=false
			touch_index=-1
	elif event is InputEventScreenDrag:
		if dragging and event.index==touch_index: track_position((event.position-origin())/scale_factor())
	elif event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		p=(event.position-origin())/scale_factor()
		if event.pressed:
			if stage==4 and TRACK.has_point(p):
				mouse_dragging=true
				track_position(p)
			else: press_at(p)
		else: mouse_dragging=false
	elif event is InputEventMouseMotion and mouse_dragging:
		track_position((event.position-origin())/scale_factor())
	else: return
	accept_event()

func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo: return
	if event.keycode==KEY_ESCAPE: go("res://scenes/tutorial/school_menu.tscn")
	elif event.keycode==KEY_ENTER: advance()
	elif stage==4:
		match event.keycode:
			KEY_LEFT: adjust(rig_length-.05)
			KEY_RIGHT: adjust(rig_length+.05)
			KEY_SPACE: probe()
			_: return
	else:
		if event.keycode==KEY_RIGHT or event.keycode==KEY_SPACE: advance()
		elif event.keycode==KEY_LEFT and stage>0: select_stage(stage-1)
	get_viewport().set_input_as_handled()
