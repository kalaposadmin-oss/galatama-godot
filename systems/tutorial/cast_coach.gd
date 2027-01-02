extends RefCounted
## Read-only cast observer. Uses the existing training goal threshold (0.70 m).
const Progress = preload("res://systems/tutorial/tutorial_progress.gd")
const ACCURACY := .70
var store: Progress
var seen_casts := 0
var pending_cast := false
var consecutive_errors := 0
var consecutive_successes := 0
var message := "Bidik air, tarik tombol ayun, lalu lepaskan."
var complete := false

func _init(progress: Progress, starting_casts: int = 0) -> void:
	store = progress
	seen_casts = starting_casts
	complete = store.snapshot("nila").missions.has("cast")
	if complete: message = "Lemparan sudah lulus. Silakan berlatih lagi."
	elif store.is_session_only(): message = "Bidik air, tarik ayun, lepas. Progres sesi ini saja."

func observe(sim: FishingSim) -> bool:
	if sim.casts > seen_casts:
		seen_casts = sim.casts
		pending_cast = true
	if not pending_cast or sim.phase == "casting": return false
	pending_cast = false
	if sim.phase != "settle": return false
	if sim.cast_error <= ACCURACY:
		consecutive_errors = 0
		consecutive_successes += 1
		if not complete:
			var err := store.complete_mission("nila","cast")
			complete = err == OK
			if complete:
				message = "Pas! Selisih %.2f m. %s" % [sim.cast_error, "Progres sesi saja." if store.is_session_only() else "Progres tersimpan."]
			else:
				message = "Lemparan pas; progres gagal disimpan. Coba lagi."
		else:
			message = "Pas! Selisih %.2f m." % sim.cast_error if consecutive_successes < 2 else "Lanjut mandiri. Lemparanmu konsisten."
	else:
		consecutive_errors += 1
		consecutive_successes = 0
		var too_far := sim.target_landing.distance_to(sim.BASE) > sim.aim.distance_to(sim.BASE)
		message = "Selisih %.2f m. %s" % [sim.cast_error,"Kurangi tenaga." if too_far else "Tambah tenaga."]
		if consecutive_errors >= 2:
			message = "Coba %s ayunan; bidik dekat dulu." % ("lebih pelan" if too_far else "lebih kuat")
	return true
