extends RefCounted
## Stores learning checkpoints, never active fishing state. One local profile.
const Catalog = preload("res://systems/tutorial/tutorial_catalog.gd")
const WebStorage = preload("res://systems/tutorial/web_progress_storage.gd")
const VERSION = 1
const DEFAULT_PATH = "user://tutorial_progress.json"
var path: String
var load_error: Error = OK
var data: Dictionary = {"version": VERSION, "lessons": {}, "auto_help": true}

# Native save files remain unchanged; Web uses a browser-local key with a
# session fallback. Optional backend is for deterministic storage tests.
var web_storage: RefCounted

func _init(save_path: String = DEFAULT_PATH, browser_backend: RefCounted = null) -> void:
	path = save_path
	web_storage = browser_backend
	if web_storage == null and OS.has_feature("web") and path == DEFAULT_PATH:
		web_storage = WebStorage.new()
	var raw := ""
	if web_storage != null:
		raw = web_storage.read_text()
	# Migrate the previous user:// profile when the new browser key is absent.
	if raw.is_empty():
		if not FileAccess.file_exists(path):
			return
		raw = FileAccess.get_file_as_string(path)
	var parsed: Variant = JSON.parse_string(raw)
	if not parsed is Dictionary or parsed.get("version") != VERSION or not parsed.get("lessons") is Dictionary or not parsed.get("auto_help") is bool:
		_unreadable()
		return
	for id in parsed.lessons:
		var entry: Variant = parsed.lessons[id]
		if Catalog.find(id) == null or not _valid_entry(id, entry):
			_unreadable()
			return
	data = parsed

func _unreadable() -> void:
	if web_storage != null:
		# Let the player learn without destroying the original saved data.
		web_storage.preserve_unreadable()
	else:
		load_error = ERR_FILE_CORRUPT

func is_session_only() -> bool:
	return web_storage != null and web_storage.is_temporary()

func _valid_entry(id: String, entry: Variant) -> bool:
	if not entry is Dictionary:
		return false
	if not entry.get("started") is bool or not entry.get("completed") is bool or not entry.get("missions") is Array:
		return false
	for key in ["practice_catches", "challenge_catches", "best_score"]:
		var n: Variant = entry.get(key)
		if not (n is float or n is int) or n < 0 or n > 100000000 or floorf(n) != n:
			return false
	if entry.has("challenge_score_total"):
		var total: Variant = entry.challenge_score_total
		if not (total is int or total is float) or total < 0 or total > 100 * entry.challenge_catches or floorf(total) != total:
			return false
	if entry.best_score > 100 or entry.missions.size() > Catalog.find(id).missions.size():
		return false
	for i in entry.missions.size():
		if entry.missions[i] != Catalog.find(id).missions[i]:
			return false
	if entry.challenge_catches > Catalog.find(id).challenge_target:
		return false
	if entry.completed and (entry.missions.size() != Catalog.find(id).missions.size() or entry.challenge_catches < Catalog.find(id).challenge_target):
		return false
	return true

func snapshot(id: String) -> Dictionary:
	return data.lessons.get(id, {"started": false, "completed": false, "missions": [], "practice_catches": 0, "challenge_catches": 0, "best_score": 0}).duplicate(true)

func is_unlocked(id: String) -> bool:
	var lesson := Catalog.find(id)
	return lesson != null and (lesson.prerequisite.is_empty() or bool(snapshot(lesson.prerequisite).completed))

func status(id: String) -> String:
	if not is_unlocked(id): return "locked"
	var p := snapshot(id)
	if p.completed: return "completed"
	return "started" if p.started else "available"

func next_mission(id: String) -> String:
	var lesson := Catalog.find(id)
	if lesson == null: return ""
	var index: int = snapshot(id).missions.size()
	return lesson.missions[index] if index < lesson.missions.size() else ""

func begin(id: String) -> Error:
	if load_error != OK: return load_error
	if not is_unlocked(id): return ERR_UNAUTHORIZED
	var p := snapshot(id)
	if p.started: return OK
	p.started = true
	return _store(id, p)

func record_practice_catch(id: String) -> Error:
	if not is_unlocked(id): return ERR_UNAUTHORIZED
	var p := snapshot(id)
	if not p.started: return ERR_INVALID_PARAMETER
	p.practice_catches = mini(int(p.practice_catches) + 1, 100000000)
	return _store(id, p)

# These methods are for the future guided mission controller, never the menu or free practice.
func complete_mission(id: String, mission: String) -> Error:
	if not is_unlocked(id): return ERR_UNAUTHORIZED
	var p := snapshot(id)
	if not p.started or mission.is_empty(): return ERR_INVALID_PARAMETER
	if mission in p.missions: return OK
	if next_mission(id) != mission: return ERR_INVALID_PARAMETER
	p.missions.append(mission)
	return _store(id, p)

func record_challenge_catch(id: String, score: int = 0) -> Error:
	if not is_unlocked(id): return ERR_UNAUTHORIZED
	var lesson := Catalog.find(id)
	var p := snapshot(id)
	if not p.started or not next_mission(id).is_empty() or lesson.challenge_target <= 0:
		return ERR_INVALID_PARAMETER
	if int(p.challenge_catches) < lesson.challenge_target:
		p.challenge_score_total = int(p.get("challenge_score_total",0)) + clampi(score,0,100)
		p.challenge_catches = int(p.challenge_catches) + 1
	return _store(id, p)

func finish(id: String, score: int) -> Error:
	if not is_unlocked(id): return ERR_UNAUTHORIZED
	var p := snapshot(id)
	if not p.started or not next_mission(id).is_empty() or p.challenge_catches < Catalog.find(id).challenge_target or score < 0 or score > 100:
		return ERR_INVALID_PARAMETER
	p.completed = true
	p.best_score = maxi(int(p.best_score), score)
	return _store(id, p)

func _store(id: String, p: Dictionary) -> Error:
	if load_error != OK: return load_error
	var updated := data.duplicate(true)
	updated.lessons[id] = p
	if web_storage != null:
		web_storage.write_text(JSON.stringify(updated))
		data = updated
		return OK
	var file := FileAccess.open(path + ".tmp", FileAccess.WRITE)
	if file == null: return FileAccess.get_open_error()
	file.store_string(JSON.stringify(updated))
	file.flush()
	var err := file.get_error()
	file.close()
	if err != OK: return err
	err = DirAccess.rename_absolute(ProjectSettings.globalize_path(path + ".tmp"), ProjectSettings.globalize_path(path))
	if err == OK: data = updated
	return err
