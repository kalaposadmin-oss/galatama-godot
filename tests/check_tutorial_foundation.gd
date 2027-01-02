extends SceneTree
const Progress = preload("res://systems/tutorial/tutorial_progress.gd")
const Session = preload("res://systems/tutorial/tutorial_session.gd")
const Catalog = preload("res://systems/tutorial/tutorial_catalog.gd")
const School = preload("res://scenes/tutorial/school_menu.tscn")
const Menu = preload("res://scripts/main_menu_hud.gd")
var failures := 0
var checks := 0

func _initialize() -> void:
	call_deferred("run")

func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error(label)

func run() -> void:
	var path := "user://tutorial_test_%s.json" % Time.get_ticks_usec()
	# Explicit counts and order prevent an empty exported definition from passing
	# merely because the mission-loop never runs.
	check(Catalog.find("nila").missions==PackedStringArray(["introduction","cast","float","strike","fight","landing"]), "Nila curriculum exported exactly")
	check(Catalog.find("lele").missions==PackedStringArray(["depth","float","strike","fight","landing"]), "Lele curriculum exported exactly")
	check(Catalog.find("bawal").missions==PackedStringArray(["equipment","cast","float","strike","fight","landing"]), "Bawal curriculum exported exactly")
	var store := Progress.new(path)
	check(store.status("nila") == "available", "Nila must be available")
	check(not store.is_unlocked("lele") and not store.is_unlocked("bawal"), "Initial lock")
	check(store.begin("lele") == ERR_UNAUTHORIZED and store.begin("unknown") == ERR_UNAUTHORIZED, "Prevent locked lesson start")
	check(store.begin("nila") == OK, "Begin persists")
	var session := Session.new(store,"nila")
	session.observe_landed(1)
	session.observe_landed(1)
	session.observe_landed(2)
	check(store.snapshot("nila").practice_catches == 2, "No duplicate landing counts")
	var loaded := Progress.new(path)
	check(loaded.load_error == OK and loaded.status("nila") == "started" and loaded.snapshot("nila").practice_catches == 2, "Reload progress")
	check(loaded.finish("nila",100) != OK and loaded.record_challenge_catch("nila") != OK, "Practice cannot complete guided lesson")
	check(loaded.complete_mission("nila","fight") != OK, "Mission order enforced")
	for mission in Catalog.find("nila").missions:
		check(loaded.complete_mission("nila",mission) == OK, "Complete mission " + mission)
	check(loaded.complete_mission("nila","cast") == OK and loaded.snapshot("nila").missions.size()==6, "Replay idempotent")
	for i in 4:
		check(loaded.record_challenge_catch("nila") == OK, "Challenge save")
	check(loaded.finish("nila",60) != OK, "Cannot skip fifth catch")
	check(loaded.record_challenge_catch("nila") == OK and loaded.finish("nila",60) == OK, "Completion regardless of score")
	check(loaded.is_unlocked("lele") and not loaded.is_unlocked("bawal"), "Unlock Lele only")
	check(loaded.begin("lele") == OK, "Lele progress API")
	for mission in Catalog.find("lele").missions:
		check(loaded.complete_mission("lele",mission) == OK, "Lele mission API")
	check(loaded.finish("lele",20) != OK, "Lele requires challenge catches")
	for i in range(5):
		check(loaded.record_challenge_catch("lele",20) == OK, "Lele challenge catch")
	check(loaded.finish("lele",20) == OK and loaded.is_unlocked("bawal"), "Bawal unlock independent of score")
	check(Progress.new(path).status("nila") == "completed", "Completed state persisted")
	var future := path + ".future"
	var file := FileAccess.open(future,FileAccess.WRITE)
	file.store_string('{"version":99,"lessons":{},"auto_help":true}')
	file.close()
	var future_store := Progress.new(future)
	check(future_store.load_error != OK and future_store.begin("nila") != OK, "Future schema protected")
	check(FileAccess.get_file_as_string(future).contains('99'), "Future file unchanged")
	# Test school layout at logical desktop, 16:9 phone, 20:9 phone, tablet landscape.
	var school = School.instantiate()
	school.progress = store
	root.add_child(school)
	await process_frame
	for dimensions in [Vector2(1280,720),Vector2(640,360),Vector2(844,390),Vector2(1024,768)]:
		school.set_anchors_preset(Control.PRESET_TOP_LEFT)
		school.size = dimensions
		await process_frame
		for i in 3:
			var r: Rect2 = school.button_rect(i)
			var start: Vector2 = school.screen_point(r.position)
			var end: Vector2 = school.screen_point(r.end)
			check(Rect2(Vector2.ZERO,dimensions).has_point(start) and end.x<=dimensions.x and end.y<=dimensions.y, "Button inside " + str(dimensions))
			check(r.size.y*school.scale_factor() >= 26, "Readable touch target at logical dimensions")
		# Actual selector input uses exactly the same letterbox transform as drawing.
		var touch := InputEventScreenTouch.new()
		touch.pressed = true
		touch.position = school.screen_point(school.button_rect(1).get_center())
		school._gui_input(touch)
		check(school.selected == 1 and not school.navigating,"Touch locked Lele")
		var mouse := InputEventMouseButton.new()
		mouse.button_index = MOUSE_BUTTON_LEFT
		mouse.pressed = true
		mouse.position = school.screen_point(school.button_rect(2).get_center())
		school._gui_input(mouse)
		check(school.selected == 2 and not school.navigating,"Mouse locked Bawal")
	school.free()
	var menu := Menu.new()
	root.add_child(menu)
	menu.size = Vector2(1280,720)
	menu.school_available = true
	var pressed := [0]
	menu.school_requested.connect(func(): pressed[0] += 1)
	var touch := InputEventScreenTouch.new()
	touch.pressed = true
	touch.position = Menu.SCHOOL_RECT.get_center()
	menu._gui_input(touch)
	check(pressed[0]==1,"Home school navigation signal")
	menu.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(future))
	print("TUTORIAL FOUNDATION | ", checks, " checks | ", failures, " failures")
	quit(1 if failures else 0)
