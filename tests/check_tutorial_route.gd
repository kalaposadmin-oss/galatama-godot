extends SceneTree
## Run with a fresh XDG_DATA_HOME; do not mutate an existing player profile.
const Progress = preload("res://systems/tutorial/tutorial_progress.gd")
const Coach = preload("res://systems/tutorial/cast_coach.gd")
const Sim = preload("res://scripts/fishing_sim.gd")
var failures := 0
var checks := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func drive(s: FishingSim) -> void:
	if s.phase=="bite" and s.elapsed>.96: s.strike()
	if s.phase=="fight":
		s.rod_side=clampf(-s.fish.x*.3,-1,1)
		s.rod_lift=.55
		s.reel=1. if s.tension<6.5 else 0.
		if s.ready_to_net(): s.net()

func run() -> void:
	if FileAccess.file_exists(Progress.DEFAULT_PATH):
		push_error("Use fresh isolated user data to protect player progress")
		quit(1)
		return
	change_scene_to_file("res://scenes/main_menu.tscn")
	await scene_changed
	var menu = current_scene.get_child(current_scene.get_child_count()-1).get_child(0)
	check(menu.school_available,"School button available in full game")
	menu.school_requested.emit()
	await scene_changed
	var school = current_scene
	check(school.name=="SchoolMenu","Menu navigates to school")
	school.activate(0)
	await scene_changed
	var intro = current_scene
	check(intro.name=="NilaIntro","School opens guided introduction")
	intro.set_process(false)
	for dimensions in [Vector2(1280,720),Vector2(640,360),Vector2(844,390),Vector2(1024,768)]:
		intro.set_anchors_preset(Control.PRESET_TOP_LEFT)
		intro.size = dimensions
		await process_frame
		var button = intro.NEXT
		var start: Vector2 = intro.origin()+button.position*intro.scale_factor()
		var end: Vector2 = intro.origin()+button.end*intro.scale_factor()
		check(start.x>=0 and start.y>=0 and end.x<=dimensions.x and end.y<=dimensions.y and button.size.y*intro.scale_factor()>=27,"Intro touch target "+str(dimensions))
		var touch := InputEventScreenTouch.new()
		touch.position = intro.origin()+button.get_center()*intro.scale_factor()
		touch.pressed = true
		intro.select_stage(0)
		intro._gui_input(touch)
		check(intro.stage==1,"Intro touchscreen advances on same layout")
	for i in intro.TOPICS.size():
		intro.select_stage(i)
		check(is_instance_valid(intro.model) and intro.model.find_children("*","MeshInstance3D",true,false).size()>0,"Real mesh introduction stage %d" % i)
	intro.advance()
	await scene_changed
	var demo = current_scene
	check(demo.name=="NilaCastDemo" and demo.camera.fov==52.0,"Actual original cast demonstration")
	demo.set_physics_process(false)
	demo.set_process(false)
	for i in 600:
		demo._physics_process(1./60.)
		if demo.demo_done: break
	check(demo.demo_done and demo.sim.casts==1 and demo.sim.cast_error<=.70,"Original simulated demonstration lands accurately")
	demo.replay()
	check(not demo.demo_done and demo.sim.phase=="ready","Replay resets demonstration")
	demo.finish_demo()
	check(not demo.navigating,"Cannot credit incomplete demonstration")
	for i in 600:
		demo._physics_process(1./60.)
		if demo.demo_done: break
	check(demo.demo_done and demo.sim.casts==2,"Replay uses same simulation")
	check(Progress.new().snapshot("nila").missions.is_empty(),"Automatic demo cannot credit practice")
	# Exercise the actual input path rather than invoking the transition directly.
	var click := InputEventMouseButton.new()
	click.pressed = true
	click.button_index = MOUSE_BUTTON_LEFT
	click.position = demo.demo_ui.NEXT.get_center() * demo.demo_ui.factor()
	demo.demo_ui._gui_input(click)
	check(demo.navigating, "Click Coba Sendiri transitions after demo")
	if not demo.navigating:
		quit(1)
		return
	await scene_changed
	var practice = current_scene
	check(Progress.new().snapshot("nila").missions==["introduction"],"Introduction saved only after demonstration")
	check(practice.name=="NilaGuided" and practice.camera.fov==52.0,"Original first person scene")
	change_scene_to_file("res://scenes/tutorial/nila_practice.tscn")
	await scene_changed
	practice = current_scene
	practice.set_process(false)
	practice.set_physics_process(false)
	var coach = Coach.new(practice.tutorial_session.progress, practice.sim.casts)
	var base := Sim.new()
	for s in [base,practice.sim]:
		s.rng.seed=722
		s.current=Vector3(.011,0,-.017)
		s.set_aim(Vector3(-1.5,0,-7))
		s.cast(.46)
	var frames := 0
	for i in 9000:
		for s in [base,practice.sim]:
			drive(s)
			s.step(1./60.)
		practice.tutorial_session.observe_landed(practice.sim.landed)
		coach.observe(practice.sim)
		var equal: bool = base.rng.state==practice.sim.rng.state
		for prop in base.get_property_list():
			if prop.usage & PROPERTY_USAGE_SCRIPT_VARIABLE and prop.name!="rng":
				equal=equal and base.get(prop.name)==practice.sim.get(prop.name)
		check(equal,"Simulation changed by tutorial observer")
		frames += 1
		if base.phase=="result": break
	check(base.result_ok and practice.sim.result=="Nila","Actual seeded catch")
	check(Progress.new().snapshot("nila").practice_catches==1,"Actual catch persisted")
	# Real simulation, repeated misses, successful cast, idempotency.
	var sample := Sim.new()
	coach.seen_casts = 0
	for i in 2:
		sample.reset()
		sample.set_aim(Vector3(0,0,-10))
		sample.cast(.12)
		for j in 240:
			sample.step(1./60.)
			coach.observe(sample)
			if sample.phase=="settle": break
	check(coach.consecutive_errors>=2 and coach.message.contains("ayunan"),"Repeated practical miss receives stronger advice")
	sample.reset()
	sample.set_aim(Vector3(0,0,-6))
	sample.cast(sample.ideal_power())
	for j in 240:
		sample.step(1./60.)
		coach.observe(sample)
		if sample.phase=="settle": break
	check(coach.complete and Progress.new().snapshot("nila").missions==["introduction","cast"],"Accurate actual cast persists checkpoint")
	coach.observe(sample)
	check(Progress.new().snapshot("nila").missions.size()==2,"Repeated frame no duplicate progress")
	check(not Progress.new().is_unlocked("lele"),"Batch 03A does not unlock Lele")
	practice.paused=true
	practice.pointer_down(0,root.get_visible_rect().size*Vector2(0.5,0.625))
	await scene_changed
	check(current_scene.name=="MainMenu","Pause return to main menu")
	var home = current_scene.get_child(current_scene.get_child_count()-1).get_child(0)
	home.school_requested.emit()
	await scene_changed
	check(current_scene.progress.status("nila")=="started" and current_scene.progress.snapshot("nila").practice_catches==1,"School reload displays progress")
	check(not current_scene.progress.is_unlocked("lele"),"Free practice must not unlock Lele")
	print("TUTORIAL ROUTE | ",frames," simulation frames | ",checks," checks | ",failures," failures")
	quit(1 if failures else 0)
