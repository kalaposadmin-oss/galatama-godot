extends "res://scripts/training.gd"
## Guided catch followed by five scored catches, using shared progress storage.
const Progress = preload("res://systems/tutorial/tutorial_progress.gd")
var progress: Progress
var save_error := OK
var final_score := 0
var coach: Label
var previous_hint := ""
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
	var layer := CanvasLayer.new()
	layer.layer = 2
	add_child(layer)
	coach = Label.new()
	layer.add_child(coach)
	coach.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	coach.position.y = 8
	coach.mouse_filter = Control.MOUSE_FILTER_IGNORE
	coach.add_theme_color_override("font_color", Color("#fac057"))
	coach.add_theme_color_override("font_outline_color", Color("#172b24"))
	coach.add_theme_constant_override("outline_size", 6)
	coach.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	update_coach()

func _physics_process(dt: float) -> void:
	super._physics_process(dt)
	if is_instance_valid(coach):
		if sim.landed > seen_landed:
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
		update_coach()

func update_coach() -> void:
	var hint := ""
	match sim.phase:
		"ready": hint = "Atur stopper sesuai titik jatuh, lalu lempar."
		"wait", "settle", "approach": hint = "Tunggu Lele menemukan umpan."
		"taste": hint = "Amati kambangan. Jangan buru-buru sentak."
		"bite": hint = "Tarikan mantap! Sentak." if sim.can_strike() else "Amati kambangan, tunggu tarikan jelas."
		"fight": hint = "Jaga tegangan. Lepas reel saat drag bekerja."
		"landing": hint = "Bagus, angkat dengan serok."
		"result": hint = "Latihan berhasil." if sim.result_ok else "Coba lagi. " + sim.result_tip
	var stage := "Latihan awal" if not guided_done else "Tantangan %d/5" % mini(challenge_slot+1,5)
	if challenge_done:
		stage = "5/5 selesai"
		hint = "Nilai %d/100. Bawal terbuka." % final_score
	if save_error != OK:
		hint = "Progres gagal disimpan: " + error_string(save_error)
	hint = stage + " · " + hint
	if hint != previous_hint:
		previous_hint = hint
		coach.text = "Kak Bima · " + hint
		coach.reset_size()
		coach.position.x = (get_viewport().get_visible_rect().size.x - coach.size.x) * .5
