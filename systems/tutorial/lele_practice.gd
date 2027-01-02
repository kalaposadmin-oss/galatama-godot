extends "res://scripts/training.gd"
## Guided catch followed by five scored catches, using shared progress storage.
const Progress = preload("res://systems/tutorial/tutorial_progress.gd")
var progress: Progress
var save_error := OK
var final_score := 0
var result_stage := ""
var challenge_slot := 0
var guided_done := false
var seen_landed := 0
var challenge_done := false

func _ready() -> void:
	progress = Progress.new()
	save_error = progress.begin("lele")
	if save_error == OK:
		var saved := progress.snapshot("lele")
		guided_done = progress.next_mission("lele").is_empty()
		challenge_slot = int(saved.challenge_catches)
		challenge_done = bool(saved.completed)
		final_score = int(saved.best_score)
	var rig := float(get_tree().get_meta("lele_rig_length", 1.5))
	get_tree().remove_meta("lele_rig_length")
	sim.configure_lele(mini(challenge_slot,4), rig)
	super._ready()
	fish_obj.set_species("Lele")

func _physics_process(dt: float) -> void:
	super._physics_process(dt)
	if sim.landed > seen_landed:
		result_stage = tutorial_stage()
		seen_landed = sim.landed
		if not challenge_done and save_error == OK:
			if not guided_done:
				for mission in ["depth","float","strike","fight","landing"]:
					save_error = progress.complete_mission("lele", mission)
					if save_error != OK: break
				guided_done = save_error == OK
			else:
				var capture: Dictionary = sim.last_capture
				var duration := maxf(.01,float(capture.get("duration",0)))
				var score := roundi(50.0 + 50.0 * clampf(float(capture.get("safe",0))/duration,0,1))
				save_error = progress.record_challenge_catch("lele", score)
				if save_error == OK:
					var saved := progress.snapshot("lele")
					challenge_slot = int(saved.challenge_catches)
					if challenge_slot >= 5:
						final_score = roundi(float(saved.get("challenge_score_total",0))/5.0)
						save_error = progress.finish("lele",final_score)
						challenge_done = save_error == OK
			if not challenge_done:
				sim.configure_lele(mini(challenge_slot,4), sim.lele_rig_length)

func tutorial_stage() -> String:
	if challenge_done: return "5/5 selesai"
	return "Latihan awal" if not guided_done else "Tantangan %d/5" % mini(challenge_slot+1,5)

func tutorial_hint() -> String:
	var hint := ""
	match sim.phase:
		"ready": hint = "Atur stopper sesuai titik jatuh, lalu lempar."
		"charging": hint = "Atur tenaga lemparan, lalu lepaskan."
		"casting": hint = "Perhatikan titik jatuh umpan."
		"wait", "settle", "approach": hint = "Tunggu Lele menemukan umpan."
		"taste": hint = "Amati kambangan. Jangan buru-buru sentak."
		"bite": hint = "Tarikan mantap! Sentak." if sim.can_strike() else "Amati kambangan, tunggu tarikan jelas."
		"fight": hint = "Jaga tegangan. Lepas reel saat drag bekerja."
		"landing": hint = "Bagus, angkat dengan serok."
		"result": hint = "Latihan berhasil." if sim.result_ok else "Coba lagi. " + sim.result_tip
	if challenge_done:
		hint = "Nilai %d/100. Bawal terbuka." % final_score
	if save_error != OK:
		hint = "Progres gagal disimpan: " + error_string(save_error)
	return hint

func tutorial_result_status() -> String:
	if save_error != OK: return "Progres belum tersimpan: " + error_string(save_error)
	if challenge_done: return "5/5 Lele tertangkap · Nilai %d/100" % final_score
	if not sim.result_ok: return tutorial_stage() + " · Coba lagi"
	if result_stage == "Latihan awal": return "Latihan awal selesai · Tantangan 5 Lele berikutnya"
	return result_stage + " selesai · %d/5 Lele tertangkap" % challenge_slot
