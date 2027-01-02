extends "res://ui/tutorial/nila_intro.gd"
## Uses the Nila master introduction, including its mentor, 3D camera,
## typography, buttons and common layout transform. Depth rules remain in Depth.
const Depth = preload("res://systems/fishing/pond_depth.gd")
const FishActor = preload("res://scripts/assets/fish_species_actor.gd")
const LELE_TOPICS := [
	["Kenalan dengan Lele", "Halo, aku Bima. Kamu sudah bisa mancing nila. Sekarang kita belajar mencari dasar kolam, karena lele sering mencari makanan di dekat dasar."],
	["Kenali ikan", "Lele punya sungut untuk mencari makanan. Umpan yang terlalu jauh dari dasar bisa kurang menarik. Kita ukur dulu, bukan asal lempar."],
	["Rangkaian pancing", "Stopper menentukan jarak kambangan ke kail. Geser stopper menjauh dari kail untuk memperpanjang setelan. Pemberat ukur dipasang sementara di kail."],
	["Baca kambangan", "Dengan pemberat ukur menempel di dasar, hanya ujung antena terlihat saat setelan tepat. Terlalu pendek tenggelam; terlalu panjang muncul tinggi atau rebah."],
	["Coba ukur sendiri", "Geser stopper atau tekan +/−. Cari ujung antena tepat di atas air dan senar lurus. Tekan UKUR untuk memastikan di tiga titik kolam."],
	["Siapkan umpan", "Kedalaman sudah ditemukan. Angkat rangkaian, lepas pemberat ukur dari kail, lalu pasang umpan. Pertahankan setelan stopper."]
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
var measurement_complete := false
var prep_step := 0
const FLOAT_TIP_Y := .177
const IDEAL_VISIBLE_TIP_PX := 7.0
const PLUMMET_PIXELS_PER_METER := 150.0
# One small transparent atlas rendered once from the real Godot meshes.
# No additional continuous render pass while measuring or fishing.
const ATLAS_CELL := Vector2(128,256)
const ATLAS_WORLD_HEIGHT := .55
const FLOAT_PIXELS_PER_METER := 245.0
var tackle_atlas: SubViewport

func prepare_tackle_atlas() -> void:
	if is_instance_valid(tackle_atlas): return
	tackle_atlas = SubViewport.new()
	tackle_atlas.name = "ApprovedTackleDepthAtlas"
	tackle_atlas.size = Vector2i(640,256)
	tackle_atlas.own_world_3d = true
	tackle_atlas.transparent_bg = true
	tackle_atlas.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(tackle_atlas)
	var camera := Camera3D.new()
	tackle_atlas.add_child(camera)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = ATLAS_WORLD_HEIGHT
	camera.position = Vector3(0,.035,1.5)
	camera.current = true
	var light := DirectionalLight3D.new()
	tackle_atlas.add_child(light)
	light.rotation_degrees = Vector3(-30,-30,0)
	light.light_energy = 1.4
	var environment := WorldEnvironment.new()
	environment.environment = Environment.new()
	environment.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.environment.ambient_light_color = Color.WHITE
	environment.environment.ambient_light_energy = .9
	tackle_atlas.add_child(environment)
	var m := Tackle.make_materials()
	var models := Node3D.new()
	models.name = "Models"
	tackle_atlas.add_child(models)
	var actual_float := Tackle.make_training_float(models)
	actual_float.position.x = -.55
	Detail.create_sinker(models,Vector3(-.275,0,0),1.,1,m.sinker,m.metal)
	Detail.create_hook(models,Vector3(-.05,0,0),.65,0,m.metal)
	Detail.create_depth_plummet(models,Vector3(.275,0,0),1.,m.sinker,m.metal)
	var dough := Tackle.sphere(models,Vector3(.55,0,0),Vector3(.12,.091,.116),m.bait,20)
	dough.name = "TeachingBait"
	# The exact scene meshes are now captured for use as instructional sprites.
	tackle_atlas.render_target_update_mode = SubViewport.UPDATE_ONCE

func draw_tackle(cell: int, at: Vector2, angle: float, pixels_per_meter: float, tint: Color=Color.WHITE) -> void:
	if not is_instance_valid(tackle_atlas): return
	var dimensions := Vector2(ATLAS_WORLD_HEIGHT*.5,ATLAS_WORLD_HEIGHT)*pixels_per_meter
	var offset := Vector2(0,-.035)*pixels_per_meter
	if cell==2: offset.x += .05*pixels_per_meter
	draw_set_transform(origin()+at*scale_factor(),angle,Vector2.ONE*scale_factor())
	draw_texture_rect_region(tackle_atlas.get_texture(),Rect2(-dimensions*.5+offset,dimensions),Rect2(Vector2(cell*ATLAS_CELL.x,0),ATLAS_CELL),tint)
	draw_set_transform(origin(),0,Vector2.ONE*scale_factor())

func select_stage(index: int) -> void:
	index = clampi(index,0,LELE_TOPICS.size()-1)
	if index < 5:
		measurement_complete = false
		prep_step = 0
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
	if stage >= 3:
		prepare_tackle_atlas()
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
			var actual_float := Tackle.make_training_float(model)
			actual_float.position = Vector3(0,.32,0)
			actual_float.scale = Vector3.ONE*1.8
			Tackle.cylinder_between(model,Vector3(0,.96,0),Vector3(0,-.85+Detail.DEPTH_PLUMMET_EYE.y*1.5,0),.003,.003,m.line,8)
			Tackle.sphere(model,Vector3(0,.79,0),Vector3(.035,.06,.035),m.metal,12)
			Detail.create_depth_plummet(model,Vector3(-Detail.DEPTH_PLUMMET_EYE.x*1.5,-.85,0),1.5,m.sinker,m.metal)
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
	if stage != 4: return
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
	if stage==5: return measurement_complete
	return stage != 4 or (measured and probe_progress >= 1.0 and result_state()=="upright")

func advance() -> void:
	if navigating: return
	if stage < 4:
		select_stage(stage+1)
	elif stage == 4 and can_advance():
		if target_index == targets.size()-1:
			measurement_complete = true
			prep_step = 0
			select_stage(5)
		else:
			target_index += 1
			measured = false
			queue_redraw()
	elif stage == 5 and measurement_complete:
		if prep_step < 2:
			prep_step += 1
			queue_redraw()
		else:
			get_tree().set_meta("lele_rig_length",rig_length)
			go("res://scenes/tutorial/lele_practice.tscn")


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
		var hint := {"submerged":"Terlalu pendek · panjangkan setelan.","slack":"Terlalu panjang · pendekkan setelan.","upright":"Posisi ideal · tekan UKUR."}[result_state()] as String
		if measured and probe_progress < 1.0:
			hint = "Pemberat turun menuju dasar..."
		elif measured:
			match result_state():
				"submerged": hint = "Tenggelam. Panjangkan setelan."
				"slack": hint = "Senar kendur. Pendekkan setelan."
				"upright": hint = "Tepat! Kedalaman sudah ditemukan."
		wrapped(hint,Vector2(32,510),440,19,GOLD)
	elif stage == 5:
		wrapped(["Pemberat ukur masih terpasang di kail.","Pemberat ukur sudah lepas. Gunakan pemberat biasa sesuai daya apung kambangan.","Rangkaian siap. Umpan akan berada dekat dasar."][prep_step],Vector2(32,510),440,19,GOLD)
	else:
		label("Teknik kedalaman · kelas Lele",Vector2(32,509),15,GOLD)
	if stage>0: button(PREV,"SEBELUM")
	var next_label := "LANJUT"
	if stage==3: next_label = "COBA SENDIRI"
	if stage==4: next_label = "SIAPKAN UMPAN" if target_index==targets.size()-1 else "TITIK BERIKUTNYA"
	if stage==5: next_label = ["LEPAS PEMBERAT UKUR","PASANG UMPAN","MULAI MANCING"][prep_step]
	if can_advance(): button(NEXT,next_label,true)
	else:
		panel(NEXT,Color("#294437"),Color("#426452"))
		label("UKUR HINGGA TEPAT",NEXT.position+Vector2(39,39),18,MUTED,true)
	panel(Rect2(526,26,722,52),Color(.035,.08,.067,.82))
	label(("Model 3D  ·  "+LELE_TOPICS[stage][0]) if stage<3 else ("Siapkan rangkaian memancing" if stage==5 else "Simulasi penampang kolam"),Vector2(544,59),18,WHITE,true)
	if stage==2:
		panel(Rect2(1000,248,235,188),Color(.035,.08,.067,.88))
		for i in 4:
			label(["Stopper","Kambangan","Pemberat ukur","Kail terjepit"][i],Vector2(1018,278+i*43),18,GOLD if i==0 else WHITE,true)
	if stage in [3,4]: draw_depth()
	if stage==5: draw_preparation()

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
	var surface := water.position.y+64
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
	var x := water.get_center().x-48
	var pose := rig_pose(x,surface,bottom,depth,rig_length,probe_progress)
	draw_rig(x,surface,bottom,depth,rig_length,result_state(),true,probe_progress)
	var p: Vector2 = pose.float
	var axis: Vector2 = pose.axis
	var stop: Vector2 = p+axis*49
	var w: Vector2 = pose.weight
	# Keep captions in distinct rows even if the rig has not settled yet.
	var stop_label_y := clampf(stop.y-18,surface-8,bottom-125)
	var float_label_y := clampf(p.y+25,stop_label_y+28,bottom-96)
	leader_label("Stopper",stop,Vector2(x+128,stop_label_y))
	leader_label("Kambangan",p+axis*12,Vector2(x+128,float_label_y))
	leader_label("Kail dijepit",pose.line_end,Vector2(x+128,bottom-42))
	leader_label("Pemberat ukur",w-Vector2(0,9),Vector2(x+128,bottom-12))
	label("Ideal: hanya ujung antena di atas air",Vector2(water.position.x+8,bottom+62),15,GOLD,true)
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
	var difference := length-depth
	var slack := maxf(0.0,difference-Depth.PLUMB_TOLERANCE)
	var state := Depth.plumb_state(depth,length)
	# The meter-based acceptance stays in PondDepth. Art is enlarged for teaching:
	# reference is the small visible red tip, not a fixed paint boundary.
	var angle := smoothstep(.04,.65,slack)*PI*.48*t
	var ideal_offset := FLOAT_TIP_Y*FLOAT_PIXELS_PER_METER-IDEAL_VISIBLE_TIP_PX
	var target_y := surface+ideal_offset*cos(angle)
	if state=="submerged":
		target_y = surface+FLOAT_TIP_Y*FLOAT_PIXELS_PER_METER+2.0+maxf(0.0,-difference-Depth.PLUMB_TOLERANCE)*meters*.75
	elif state=="slack":
		target_y -= minf(28.0,slack*meters*.65)*(1.0-smoothstep(.2,.65,slack))
	target_y = minf(target_y,bottom-50.0)
	var p := Vector2(x,lerpf(surface+ideal_offset,target_y,t))
	var axis := Vector2(sin(angle),-cos(angle))
	var attachment := p-axis*(.10*FLOAT_PIXELS_PER_METER)
	# The assembly origin is its flat base; its hook eye is the line endpoint.
	var eye_offset := Vector2(Detail.DEPTH_PLUMMET_EYE.x,-Detail.DEPTH_PLUMMET_EYE.y)*PLUMMET_PIXELS_PER_METER
	var w := Vector2(x-eye_offset.x,lerpf(surface+72,bottom,t))
	w.y = clampf(maxf(w.y,attachment.y-eye_offset.y+1),surface+25,bottom)
	var line_end := w+eye_offset
	var bow := Depth.curve_bow(attachment.distance_to(line_end),slack*meters)*t
	var points := PackedVector2Array()
	for i in range(25):
		var u := float(i)/24.0
		var q := attachment.lerp(line_end,u)
		q.x += sin(PI*u)*bow
		q.y = minf(q.y,bottom)
		points.append(q)
	return {"points":points,"float":p,"weight":w,"axis":axis,"slack":slack,"angle":angle,"line_end":line_end,"tip":p+axis*FLOAT_TIP_Y*FLOAT_PIXELS_PER_METER}


func draw_rig(x: float, surface: float, bottom: float, depth: float, length: float, _state: String, emphasis: bool, progress: float=1.0) -> void:
	var pose := rig_pose(x,surface,bottom,depth,length,progress)
	var p: Vector2 = pose.float
	var w: Vector2 = pose.weight
	var axis: Vector2 = pose.axis
	var tint := WHITE if emphasis else MUTED
	draw_polyline(pose.points,tint,2,true)
	# Stopper is a separate rubber piece on the main line, not a second float.
	var stop := p+axis*49
	draw_line(p+axis*42,stop+axis*7,tint,1.3,true)
	draw_line(stop-axis*3,stop+axis*3,Color("#171c16"),5,true)
	draw_line(stop-axis*3,stop+axis*3,Color("#b8bca2"),1,true)
	draw_tackle(0,p,pose.angle,FLOAT_PIXELS_PER_METER,tint)
	draw_tackle(3,w,0,PLUMMET_PIXELS_PER_METER,tint)

func draw_preparation() -> void:
	panel(CHART,Color(.035,.08,.067,.96))
	label(["1. Angkat rangkaian ukur","2. Pemberat ukur sudah dilepas","3. Umpan siap digunakan"][prep_step],Vector2(548,145),23,WHITE,true)
	label("Stopper tetap %.2f m" % rig_length,Vector2(548,180),19,GOLD,true)
	var x := 836.0
	var tint := WHITE
	var p := Vector2(x,259)
	var float_scale := 345.0
	draw_line(p-Vector2(0,80),p-Vector2(0,61),tint,1.5,true)
	draw_line(p-Vector2(0,76),p-Vector2(0,68),Color("#171c16"),5,true)
	draw_tackle(0,p,0,float_scale,tint)
	leader_label("Kambangan",p,Vector2(1010,260))
	var start := p+Vector2(0,.10*float_scale)
	if prep_step==0:
		var scale_px := 550.0
		var base := Vector2(x-Detail.DEPTH_PLUMMET_EYE.x*scale_px,485)
		var eye := base+Vector2(Detail.DEPTH_PLUMMET_EYE.x,-Detail.DEPTH_PLUMMET_EYE.y)*scale_px
		draw_line(start,eye,tint,2,true)
		draw_tackle(3,base,0,scale_px,tint)
		leader_label("Pemberat ukur",base-Vector2(0,25),Vector2(1010,465))
		leader_label("Kail dijepit",eye+Vector2(0,15),Vector2(1010,410))
	else:
		var hook_scale := 330.0
		var hook := Vector2(x,478)
		var eye := hook-Vector2(0,.17*.65*hook_scale)
		draw_line(start,eye,tint,2,true)
		draw_tackle(1,Vector2(x,352),0,220.,tint)
		draw_tackle(2,hook,0,hook_scale,tint)
		leader_label("Pemberat biasa",Vector2(x,352),Vector2(1010,352))
		if prep_step==2:
			var bait := hook+Vector2(22,24)
			draw_tackle(4,bait,0,330.,tint)
			leader_label("Umpan pada kail",bait,Vector2(1010,494))
		else:
			leader_label("Kail kosong",hook,Vector2(1010,480))
	label("Rangkaian diperbesar untuk belajar.",Vector2(548,565),15,MUTED)

func leader_label(value: String, at: Vector2, label_at: Vector2) -> void:
	draw_line(at,Vector2(label_at.x-12,label_at.y-5),Color(.65,.79,.72,.85),1,true)
	label(value,label_at,15,WHITE)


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
