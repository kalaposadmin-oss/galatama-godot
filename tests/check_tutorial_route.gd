extends SceneTree
## Run with a fresh XDG_DATA_HOME; do not mutate an existing player profile.
const Progress = preload("res://systems/tutorial/tutorial_progress.gd")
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
	var practice = current_scene
	check(practice.name=="NilaPractice" and practice.camera.fov==52.0,"Original first person scene")
	practice.set_process(false)
	practice.set_physics_process(false)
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
		var equal: bool = base.rng.state==practice.sim.rng.state
		for prop in base.get_property_list():
			if prop.usage & PROPERTY_USAGE_SCRIPT_VARIABLE and prop.name!="rng":
				equal=equal and base.get(prop.name)==practice.sim.get(prop.name)
		check(equal,"Simulation changed by tutorial observer")
		frames += 1
		if base.phase=="result": break
	check(base.result_ok and practice.sim.result=="Nila","Actual seeded catch")
	check(Progress.new().snapshot("nila").practice_catches==1,"Actual catch persisted")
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
