extends SceneTree

const Progress = preload("res://systems/tutorial/tutorial_progress.gd")
const Storage = preload("res://systems/tutorial/web_progress_storage.gd")
var checks := 0
var failures := 0

class MockBrowser extends "res://systems/tutorial/web_progress_storage.gd":
	static var disk := ""
	static var denied := false
	func browser_read() -> Variant:
		return null if denied else disk
	func browser_write(value: String) -> Variant:
		if denied: return false
		disk = value
		return true

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func restart_session() -> void:
	Storage.session_text = ""
	Storage.temporary = false
	Storage.preserve_existing = false

func run() -> void:
	var path := "user://web_test_%s.json" % Time.get_ticks_usec()
	# Old saves remain valid and migrate to the new store on next checkpoint.
	var old := Progress.new(path)
	check(old.begin("nila")==OK,"Legacy started")
	var old_text := FileAccess.get_file_as_string(path)
	var menu := Progress.new(path,MockBrowser.new())
	check(menu.status("nila")=="started","Read existing old save")
	check(menu.complete_mission("nila","introduction")==OK,"Web overwrite-independent checkpoint")
	check(menu.complete_mission("nila","introduction")==OK,"Replay idempotent")
	check(not menu.is_session_only(),"Available browser storage")
	restart_session()
	var practice := Progress.new(path,MockBrowser.new())
	check(practice.snapshot("nila").missions==["introduction"],"Reload persistent browser profile")
	check(practice.complete_mission("nila","cast")==OK,"Cast checkpoint works")
	check(FileAccess.get_file_as_string(path)==old_text,"Old file unchanged")
	check(not practice.is_unlocked("lele"),"No false lesson unlock")
	# Block browser persistence; the same player can continue across scenes.
	MockBrowser.denied = true
	restart_session()
	var school := Progress.new(path,MockBrowser.new())
	check(school.begin("nila")==OK and school.complete_mission("nila","introduction")==OK,"Blocked storage does not block demo")
	check(school.is_session_only(),"Temporary progress disclosed")
	var next := Progress.new(path,MockBrowser.new())
	check(next.snapshot("nila").missions==["introduction"],"Session checkpoint survives new scene")
	check(next.complete_mission("nila","cast")==OK and next.is_session_only(),"Practice works even without durable storage")
	check(Progress.new(path,MockBrowser.new()).snapshot("nila").missions==["introduction","cast"],"Session updates visible")
	check(not next.is_unlocked("lele"),"Block storage does not unlock Lele")
	# A corrupt or future profile must not be overwritten.
	MockBrowser.denied = false
	MockBrowser.disk = '{"version":99}'
	restart_session()
	var damaged := Progress.new(path,MockBrowser.new())
	check(damaged.begin("nila")==OK and damaged.complete_mission("nila","introduction")==OK,"Unreadable profile allows temporary learning")
	check(damaged.is_session_only(),"Unreadable profile warning")
	check(MockBrowser.disk=='{"version":99}',"Preserve future browser profile")
	check(Progress.new(path,MockBrowser.new()).snapshot("nila").missions==["introduction"],"Temporary recovery survives scene")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("WEB PROGRESS | ",checks," checks | ",failures," failures")
	quit(1 if failures else 0)
