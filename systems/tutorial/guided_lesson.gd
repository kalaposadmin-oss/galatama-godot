extends RefCounted
## Tutorial-specific state and feedback, independent of rendering/input.
const Encounters = preload("res://resources/tutorial/nila_challenge_profiles.gd")
const Checkpoint = preload("res://systems/tutorial/fishing_checkpoint.gd")
const TARGET := Vector3(-1.5, 0, -6)
const SCORE_SCALE := 3.5
const PASS_RADIUS := 0.70
const CHALLENGE_TARGET := 5
enum Stage { AIM, CAST, FLOAT, STRIKE, FIGHT, NET, GUIDED_DONE, ASSISTED, CHALLENGE, COMPLETE }
var stage := Stage.AIM
var frozen := ""
var message := ""
var errors: Dictionary = {}
var checkpoints: Dictionary = {}
var progress
var sim: FishingSim
var showed_nibble := false
var net_available := false
var challenge_attempt_start := 0
var challenge_count := 0
var challenge_total := 0
var replay_challenge := false
var challenge_last_landed := 0
var storage_warning := ""
signal changed

func _init(s: FishingSim, store, replay: bool = false) -> void:
	sim = s
	progress = store
	message = "Ketuk lingkaran hijau pada air atau arahkan joystick."
	var saved: Dictionary = progress.snapshot("nila")
	if replay and saved.completed:
		replay_challenge = true
		stage = Stage.CHALLENGE
		frozen = "resume_challenge"
		message = "Ulangi lima karakter nila. Kelulusan dan rekor lama tetap aman."
		prepare_encounter()
	elif saved.missions.size() == 6 and not saved.completed:
		if saved.challenge_catches > 0:
			stage = Stage.CHALLENGE
			challenge_count = int(saved.challenge_catches)
			challenge_total = int(saved.get("challenge_score_total",0))
			prepare_encounter()
			frozen = "resume_challenge"
			message = "Lanjutkan tantangan. %d/5 nila sudah tersimpan." % saved.challenge_catches
		else:
			stage = Stage.ASSISTED
			frozen = "resume_assisted"
			message = "Panduan sudah lulus. Lanjutkan latihan terbimbing."

func accuracy(p: Vector3) -> int:
	return floori(clampf(100.0 * (1.0 - distance(p)/SCORE_SCALE) + .00001,0,100))

func distance(p: Vector3) -> float:
	return Vector2(p.x-TARGET.x,p.z-TARGET.z).length()

func mark(mission: String) -> void:
	var err: Error = progress.complete_mission("nila",mission)
	if err != OK:
		storage_warning = "Progres belum tersimpan: " + error_string(err)

func save_checkpoint(which: String) -> void:
	checkpoints[which] = Checkpoint.new(sim)

func freeze(reason: String, text: String) -> void:
	frozen = reason
	message = text
	changed.emit()

func fail(which: String, text: String, advice: String) -> void:
	errors[which] = int(errors.get(which,0)) + 1
	if errors[which] >= 2:
		text += " " + advice
	freeze("retry_"+which,text)

func aim_rejected() -> void:
	if stage == Stage.AIM and frozen.is_empty():
		errors["aim"] = int(errors.get("aim",0))+1
		message = "Bidikan masih jauh. Ketuk tepat di tengah lingkaran hijau."
		changed.emit()

func observe() -> void:
	if not frozen.is_empty(): return
	match stage:
		Stage.AIM:
			if sim.phase == "ready" and distance(sim.aim) <= PASS_RADIUS:
				stage = Stage.CAST
				save_checkpoint("cast")
				freeze("aim_ok","Bidikan %d%%. Tahan AYUN, arahkan tenaga ke tanda hijau, lalu lepas." % accuracy(sim.aim))
		Stage.CAST:
			if sim.phase == "settle":
				if distance(sim.target_landing) > PASS_RADIUS:
					fail("cast","Akurasi jatuh %d%%. Ulangi lemparan saja." % accuracy(sim.target_landing),"Ikuti tanda tenaga hijau; jangan terlalu kuat.")
				else:
					mark("cast")
					stage = Stage.FLOAT
					save_checkpoint("float")
					freeze("cast_ok","Lemparan %d%%. Sekarang lihat jendela kambangan." % accuracy(sim.target_landing))
		Stage.FLOAT:
			if sim.phase == "result":
				fail("float",sim.result,"Kedutan kecil belum berarti ikan membawa umpan.")
			elif sim.phase == "taste" and not showed_nibble and not sim.taste_centers.is_empty() and sim.elapsed >= sim.taste_centers[0]:
				showed_nibble = true
				freeze("nibble","Kambangan berkedut kecil. Jangan sentak dulu; tunggu tarikan menetap.")
			elif sim.can_strike():
				mark("float")
				stage = Stage.STRIKE
				save_checkpoint("strike")
				freeze("strike","Kambangan ditarik menetap. Tekan SENTAK sekarang.")
		Stage.STRIKE:
			if sim.phase == "fight":
				mark("strike")
				stage = Stage.FIGHT
				save_checkpoint("fight")
				message = "Putar reel saat tarikan reda. Lepas reel saat ikan lari. Serok saat tombol SEROK muncul."
				changed.emit()
			elif sim.phase == "result":
				fail("strike",sim.result,"Tekan SENTAK saat tarikan menetap.")
		Stage.FIGHT:
			if sim.phase == "result":
				fail("fight",sim.result,"Lepas reel saat ikan lari, longgarkan drag bila perlu.")
			elif sim.phase == "landing":
				# Credit the fight only once the player actually nets the fish.
				mark("fight")
				stage = Stage.NET
				message = "Angkat ikan dengan serok."
				changed.emit()
			elif sim.phase == "fight":
				# Readiness can come and go with natural fish movement. Never freeze
				# or force a stage switch merely because SEROK is available.
				var ready := sim.ready_to_net()
				if ready and not net_available:
					save_checkpoint("net")
				net_available = ready
		Stage.NET:
			if sim.phase == "result":
				if sim.result_ok:
					mark("landing")
					stage = Stage.GUIDED_DONE
					if progress.snapshot("nila").completed:
						freeze("complete","Panduan berhasil diulang. Rekor kelas sebelumnya tetap tersimpan.")
					else:
						freeze("guided_done","Nila berhasil diangkat. Berikutnya satu tangkapan dengan bantuan biasa.")
				else:
					fail("net",sim.result,"Serok saat ikan dekat dan lelah.")
		Stage.ASSISTED:
			if sim.phase == "result" and sim.result_ok:
				freeze("assisted_done","Bagus! Sekarang tangkap lima nila tanpa freeze panduan.")
		Stage.CHALLENGE:
			if sim.phase == "result" and sim.result_ok and sim.landed > challenge_last_landed:
				challenge_last_landed = sim.landed
				var attempts := maxi(1,sim.casts-challenge_attempt_start)
				challenge_attempt_start = sim.casts
				var score := capture_score(attempts)
				var err: Error = OK if replay_challenge else progress.record_challenge_catch("nila",score)
				if err != OK:
					storage_warning = "Progres belum tersimpan: "+error_string(err)
				else:
					challenge_count += 1
					challenge_total += score
					if challenge_count >= CHALLENGE_TARGET:
						finish_challenge()
					else:
						prepare_encounter()

func prepare_encounter() -> void:
	sim.challenge_profile = Encounters.slot(challenge_count)

func challenge_hint() -> String:
	return "%d/5 tertangkap · Ikan %d: %s" % [challenge_count,mini(challenge_count+1,5),String(sim.challenge_profile.get("skill","Gunakan teknik memancing"))]

func capture_score(attempts: int) -> int:
	# Initial evaluation tuning, only for school; not a gameplay parameter.
	var cast_accuracy := clampf(1.0-sim.cast_error/SCORE_SCALE,0,1)
	var safety := clampf(sim.safe_seconds/maxf(.01,sim.fight_elapsed),0,1)
	return clampi(roundi((25*cast_accuracy+20*sim.hook_quality+25*safety+15+15.0/attempts)),0,100)

func finish_challenge() -> void:
	var score := roundi(float(challenge_total)/CHALLENGE_TARGET)
	var err: Error = progress.finish("nila",score)
	if err != OK:
		storage_warning = "Progres belum tersimpan: "+error_string(err)
	stage = Stage.COMPLETE
	freeze("complete","5 nila selesai. Nilai %d/100. Tidak wajib mengulang." % score)

func resume() -> void:
	var reason := frozen
	frozen = ""
	if reason.begins_with("retry_"):
		var key := reason.trim_prefix("retry_")
		checkpoints[key].restore(sim)
		match key:
			"cast": stage = Stage.CAST
			"float": stage = Stage.FLOAT; showed_nibble = false
			"strike": stage = Stage.STRIKE; frozen = "strike"
			"fight": stage = Stage.FIGHT; net_available = false
			"net": stage = Stage.FIGHT; net_available = false
		message = "Coba lagi tahap ini. Tahap sebelumnya tetap lulus."
	elif reason == "strike":
		sim.strike()
	elif reason == "guided_done":
		stage = Stage.ASSISTED
		sim.reset()
	elif reason == "assisted_done":
		stage = Stage.CHALLENGE
		challenge_attempt_start = sim.casts
		challenge_last_landed = sim.landed
		sim.reset()
		challenge_count = int(progress.snapshot("nila").challenge_catches)
		challenge_total = int(progress.snapshot("nila").get("challenge_score_total",0))
		prepare_encounter()
		if challenge_count >= CHALLENGE_TARGET:
			finish_challenge()
	changed.emit()

func title() -> String:
	return ["1/3  ·  BIDIK","1/3  ·  LEMPAR","2/3  ·  BACA KAMBANGAN","3/3  ·  SENTAK SAMPAI SEROK","3/3  ·  SENTAK SAMPAI SEROK","3/3  ·  SENTAK SAMPAI SEROK","PANDUAN SELESAI","LATIHAN TERBIMBING","TANTANGAN 5 NILA","EVALUASI"][stage]

func action() -> String:
	if frozen.begins_with("retry_"): return "ULANG TAHAP"
	match frozen:
		"strike": return "SENTAK"
		"nibble": return "AMATI"
		"guided_done": return "LANJUT LATIHAN"
		"assisted_done": return "MULAI TANTANGAN"
		"complete": return "KEMBALI KE SEKOLAH"
		_: return "LANJUT"
