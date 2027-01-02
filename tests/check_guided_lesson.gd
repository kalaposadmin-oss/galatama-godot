extends SceneTree
const Progress = preload("res://systems/tutorial/tutorial_progress.gd")
const Encounters = preload("res://resources/tutorial/nila_challenge_profiles.gd")
const Lesson = preload("res://systems/tutorial/guided_lesson.gd")
const Checkpoint = preload("res://systems/tutorial/fishing_checkpoint.gd")
var failures := 0
var checks := 0
var game
var sim: FishingSim
var lesson: Lesson

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func click_continue(touch: bool = true) -> void:
	var pos: Vector2 = game.lesson_hud.action_rect().get_center()*root.get_visible_rect().size/Vector2(1280,720)
	if touch:
		var event := InputEventScreenTouch.new()
		event.index = 4
		event.pressed = true
		event.position = pos
		game._input(event)
		event.pressed = false
		game._input(event)
	else:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = true
		event.position = pos
		game._input(event)

func advance_native() -> void:
	sim.step(1.0/60.0)
	lesson.observe()

func run_until_frozen(limit: int = 2400) -> void:
	for i in limit:
		advance_native()
		if not lesson.frozen.is_empty(): break

func frozen_clock() -> void:
	var before := sim.clock
	var rng := sim.rng.state
	for i in 20: game._physics_process(1./60.)
	check(sim.clock==before and sim.rng.state==rng,"Freeze holds real simulation and RNG")

func run() -> void:
	var progress := Progress.new()
	check(progress.begin("nila")==OK and progress.complete_mission("nila","introduction")==OK,"Start introduction")
	change_scene_to_file("res://scenes/tutorial/nila_guided.tscn")
	await scene_changed
	game = current_scene
	game.set_process(false)
	game.set_physics_process(false)
	sim = game.sim
	lesson = game.lesson
	sim.rng.seed = 722
	sim.current = Vector3(.011,0,-.017)
	var input_pos := root.get_visible_rect().size*Vector2(.875,.84)
	game.pointer_down(0,input_pos)
	check(lesson.stage==Lesson.Stage.AIM and sim.phase=="ready","Cannot cast before aiming")
	# Real camera ray and touch path.
	var p: Vector2 = game.camera.unproject_position(lesson.TARGET)
	var touch := InputEventScreenTouch.new()
	touch.index = 2
	touch.pressed = true
	touch.position = p
	game._input(touch)
	touch.pressed = false
	game._input(touch)
	game._physics_process(1./60.)
	check(lesson.frozen=="aim_ok" and lesson.accuracy(sim.aim)>=80,"Touch aim passes fixed target")
	frozen_clock()
	click_continue()
	check(lesson.frozen.is_empty(),"Touch continues")
	sim.cast(1.0)
	run_until_frozen()
	check(lesson.frozen=="retry_cast","Strong cast fails target")
	frozen_clock()
	click_continue(false)
	check(sim.phase=="ready" and lesson.stage==Lesson.Stage.CAST,"Only cast resets")
	# Keyboard action drives real charge and cast.
	var key := InputEventKey.new()
	key.keycode = KEY_SPACE
	key.pressed = true
	game._input(key)
	for i in 20: game._physics_process(1./60.)
	key.pressed = false
	game._input(key)
	run_until_frozen()
	check(lesson.frozen=="cast_ok","Keyboard cast passes target")
	check(Progress.new().snapshot("nila").missions==["introduction","cast"],"Cast saved")
	click_continue()
	# Premature strike fails using the existing simulator.
	game.pointer_down(0,input_pos)
	lesson.observe()
	check(lesson.frozen=="retry_float","Early strike requires float retry")
	click_continue()
	check(sim.phase=="settle" and lesson.stage==Lesson.Stage.FLOAT,"Retry resumes landed float")
	run_until_frozen()
	check(lesson.frozen=="nibble","First actual nip freezes")
	frozen_clock()
	click_continue()
	run_until_frozen()
	check(lesson.frozen=="strike" and sim.can_strike(),"Actual sustained bite freezes at valid window")
	frozen_clock()
	click_continue(false)
	lesson.observe()
	check(lesson.frozen.is_empty() and sim.phase=="fight" and lesson.stage==Lesson.Stage.FIGHT,"Sentak transitions directly into fight without pause")
	var fish_state := Checkpoint.new(sim)
	var fight_rng := sim.rng.state
	var fight_clock := sim.clock
	var fish_start := sim.fish
	key.pressed = true
	game._input(key)
	for i in 30: game._physics_process(1./60.)
	check(sim.clock>fight_clock and sim.fight_elapsed>=.49 and sim.fish!=fish_start,"Real fight advances continuously immediately after strike")
	check(lesson.frozen.is_empty() and sim.reel>0,"Normal reel control accepted immediately")
	key.pressed = false
	game._input(key)
	game._physics_process(1./60.)
	check(sim.reel==0 and lesson.frozen.is_empty(),"Native reel releases without tutorial interruption")
	# Inject a failure via the existing failure path, then verify exact checkpoint.
	sim.fail("Senar putus.")
	lesson.observe()
	check(lesson.frozen=="retry_fight","Fight failure routes to fight checkpoint")
	click_continue()
	check(sim.phase=="fight" and sim.rng.state==fight_rng and sim.fish==fish_state.values.fish and sim.line_wear==fish_state.values.line_wear,"Fight state restored")
	# Actual fish motion, tension and reel simulation, with NO instructional pause.
	var saw_drag := false
	var uninterrupted := true
	for i in 12000:
		if not lesson.frozen.is_empty():
			uninterrupted = false
			break
		if sim.ready_to_net(): break
		sim.rod_side=clampf(-sim.fish.x*.3,-1,1)
		sim.rod_lift=.55
		sim.reel=1. if sim.tension<6.5 else 0.
		advance_native()
		saw_drag = saw_drag or sim.payout or sim.tension>=9.4
	check(saw_drag and uninterrupted,"Actual drag/strong pull never interrupts fight")
	check(lesson.frozen.is_empty() and lesson.stage==Lesson.Stage.FIGHT and sim.ready_to_net(),"Natural fight reaches live net opportunity")
	check(Progress.new().snapshot("nila").missions==["introduction","cast","float","strike"],"Net opportunity alone does not credit fight")
	# Use actual touchscreen action button, not a scripted net invocation.
	var net_touch := InputEventScreenTouch.new()
	net_touch.index = 3
	net_touch.position = input_pos
	net_touch.pressed = true
	game._input(net_touch)
	net_touch.pressed = false
	game._input(net_touch)
	check(sim.phase=="landing" and lesson.frozen.is_empty(),"Serok works on original touch control with no extra click")
	var landing_frames := 0
	while sim.phase=="landing" and landing_frames<300:
		game._physics_process(1./60.)
		landing_frames += 1
		if sim.phase=="landing" and not lesson.frozen.is_empty():
			uninterrupted = false
			break
	check(uninterrupted and landing_frames>=140,"Entire native landing animation completes uninterrupted")
	check(lesson.frozen=="guided_done" and sim.result_ok and sim.landed==1,"Native net yields catch")
	check(Progress.new().snapshot("nila").missions.size()==6,"All guided checkpoints saved")
	check(not Progress.new().is_unlocked("lele"),"Guided catch alone does not unlock")
	click_continue()
	check(lesson.stage==Lesson.Stage.ASSISTED and sim.phase=="ready","Assisted practice starts without freeze")
	# Complete real catches with deterministic native driver.
	for catch_index in 6:
		sim.reset()
		sim.rng.seed = 722
		sim.current = Vector3(.011,0,-.017)
		sim.set_aim(Vector3(-1.5,0,-7))
		sim.cast(.46)
		if catch_index>0:
			check(sim.profile.name==Encounters.slot(catch_index-1).name,"Actual challenge slot "+str(catch_index))
		for i in 9000:
			if sim.phase=="bite" and sim.elapsed>.28: sim.strike()
			if sim.phase=="fight":
				sim.rod_side=clampf(-sim.fish.x*.3,-1,1)
				sim.rod_lift=.55
				sim.reel=1. if sim.tension<6.5 else 0.
				if sim.ready_to_net(): sim.net()
			advance_native()
			if sim.phase=="result": break
		check(sim.result_ok,"Natural catch "+str(catch_index))
		if catch_index==0:
			check(lesson.frozen=="assisted_done","Assisted completion prompt")
			click_continue()
			check(lesson.stage==Lesson.Stage.CHALLENGE,"Challenge starts")
			sim.cast(sim.ideal_power())
			for i in 1200:
				advance_native()
				if sim.phase=="taste": break
			sim.strike()
			lesson.observe()
			check(not sim.result_ok and lesson.challenge_count==0 and sim.challenge_profile.name==Encounters.slot(0).name,"Failed attempt does not skip encounter")
			sim.reset()
		elif catch_index<5:
			check(lesson.frozen.is_empty(),"Challenge has no teaching freeze")
			check(not Progress.new().is_unlocked("lele"),"No early unlock")
	var saved := Progress.new()
	check(lesson.frozen=="complete" and saved.snapshot("nila").challenge_catches==5 and saved.snapshot("nila").completed,"Five actual captures finish class")
	check(saved.snapshot("nila").best_score>=0 and saved.snapshot("nila").best_score<=100 and saved.is_unlocked("lele"),"Evaluation and unlock saved")
	# Existing completed players can actually replay from the school's button.
	click_continue()
	await scene_changed
	var school = current_scene
	var replay_touch := InputEventScreenTouch.new()
	replay_touch.pressed = true
	replay_touch.position = school.screen_point(school.replay_button_rect().get_center())
	school._gui_input(replay_touch)
	await scene_changed
	game = current_scene
	game.set_physics_process(false)
	game.set_process(false)
	lesson = game.lesson
	sim = game.sim
	check(game.name=="NilaChallengeReplay" and lesson.replay_challenge and lesson.challenge_count==0,"Completed class replay starts from first fish")
	click_continue()
	sim.rng.seed=722
	sim.cast(sim.ideal_power())
	check(sim.profile.name==Encounters.slot(0).name and Progress.new().is_unlocked("lele"),"Replay actual first profile, unlock remains")
	check(Progress.new().snapshot("nila").best_score==saved.snapshot("nila").best_score,"Previous best score is preserved")
	print("GUIDED LESSON | ",checks," checks | ",failures," failures")
	quit(1 if failures else 0)
