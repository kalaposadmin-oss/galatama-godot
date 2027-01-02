extends "res://scripts/training.gd"
## Initial playable practice; does not award curriculum completion.
var coach: Label
var previous_hint := ""
var challenge_slot := 0
var guided_done := false
var seen_landed := 0
var challenge_done := false

func _ready() -> void:
	var rig := float(get_tree().get_meta("lele_rig_length", 1.5))
	get_tree().remove_meta("lele_rig_length")
	sim.configure_lele(0, rig)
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
			if not guided_done:
				guided_done = true
			else:
				challenge_slot += 1
				challenge_done = challenge_slot >= 5
			if not challenge_done:
				sim.configure_lele(challenge_slot, sim.lele_rig_length)
		update_coach()

func update_coach() -> void:
	var hint := ""
	match sim.phase:
		"ready": hint = "Lempar umpan. Stopper %.2f m." % sim.lele_rig_length
		"wait", "settle", "approach": hint = "Tunggu Lele menemukan umpan."
		"taste": hint = "Amati kambangan. Jangan buru-buru sentak."
		"bite": hint = "Tarikan mantap! Sentak."
		"fight": hint = "Jaga tegangan. Lepas reel saat drag bekerja."
		"landing": hint = "Bagus, angkat dengan serok."
		"result": hint = "Latihan berhasil." if sim.result_ok else "Coba lagi. " + sim.result_tip
	var stage := "Latihan awal" if not guided_done else "Tantangan %d/5" % mini(challenge_slot+1,5)
	if challenge_done:
		stage = "5/5 selesai"
		hint = "Semua karakter tertangkap. Evaluasi menyusul."
	hint = stage + " · " + hint
	if hint != previous_hint:
		previous_hint = hint
		coach.text = "Kak Bima · " + hint
		coach.reset_size()
		coach.position.x = (get_viewport().get_visible_rect().size.x - coach.size.x) * .5
