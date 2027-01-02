class_name FishingSim
extends RefCounted

const Profiles = preload("res://scripts/fish_profiles.gd")
const NilaChallengePatterns = preload("res://resources/tutorial/nila_challenge_profiles.gd")
const LeleBehavior = preload("res://systems/fishing/lele_behavior.gd")
const PondDepth = preload("res://systems/fishing/pond_depth.gd")
const LEADER := 0.65
const GRAVITY := 9.81
const BASE := Vector3(0.23, 1.00, 0.63)
const BREAK_LOAD := 12.5
const DRAGS := [4.3, 5.9, 8.2]
const DRAG_NAMES := ["LONGGAR", "NORMAL", "KETAT"]
var phase := "ready"
var aim := Vector3(0, 0, -8)
var bob := Vector3(0.18, 0.22, 0.0)
var hook := Vector3(0.18, 0.0, -0.05)
var fish := Vector3(0, -0.7, -7)
var fish_velocity := Vector3.ZERO
var fish_heading := Vector3.FORWARD
var rod_tip := Vector3(0.1, 1.15, -1.38)
var rod_side := 0.0
var rod_lift := 0.0
var reel := 0.0
var reel_rate := 0.0
var payout_rate := 0.0
var power := 0.0
var line_length := 2.8
var tension := 0.0
var bend := 0.0
var payout := false
var drag_setting := 1
var line_wear := 0.0
var stamina := 1.0
var hook_quality := 1.0
var float_tilt := Vector2.ZERO
var clock := 0.0
var elapsed := 0.0
var wait_time := 0.0
var taste_time := 0.0
var taste_centers: Array[float] = []
var bite_time := 0.0
var bite_side := 1.0
var bite_target := Vector3.ZERO
var bite_origin := Vector3.ZERO
var water_drift := Vector3.ZERO
var current := Vector3.ZERO
var break_time := 0.0
var slack_time := 0.0
var fish_weight := 0.72
var fish_power := 1.0
var weight_force := 1.0
var profile: Dictionary = Profiles.DATA[0]
var profile_id := 0
var bag: Array[int] = []
var move_bag: Array[String] = []
var fight_mode := "recover"
var previous_mode := "recover"
var fight_direction := Vector3.FORWARD
var swim_direction := Vector3.FORWARD
var move_age := 0.0
var move_duration := 1.0
var fight_elapsed := 0.0
var effort := 0.0
var burden := 0.0
var final_surge := false
var flight_origin := Vector3.ZERO
var flight_velocity := Vector3.ZERO
var target_landing := Vector3.ZERO
var impact_time := -100.0
var impact_pos := Vector3.ZERO
var landing_start := Vector3.ZERO
var net_position := Vector3.ZERO
var net_start := Vector3.ZERO
var net_heading := Vector3.FORWARD
var result := ""
var result_ok := false
var result_tip := ""
var fish_visible := false
var casts := 0
var landed := 0
var best_weight := 0.0
var spot := "Tengah"
var cast_error := 0.0
var safe_seconds := 0.0
var controlled_runs := 0.0
var pulled_during_run := 0.0
var goal_id := 0
var goal_met := false
var last_capture: Dictionary = {}
var log: Array[Dictionary] = []
var rng := RandomNumberGenerator.new()
# Optional, set only by the ordered school challenge. Empty keeps the original RNG path.
var challenge_profile: Dictionary = {}
var challenge_pattern: Dictionary = {}
var challenge_pattern_history: Array[String] = []
var false_taste_cycles := 0
# Opt-in only; existing Nila and free practice retain their original path.
var lele_slot := -1
var lele_rig_length := 1.5
var lele_bottom := 1.8
var lele_pattern := ""
var lele_recent: Array[String] = []

func species_name() -> String:
	return "Lele" if lele_slot >= 0 else "Nila"

func configure_lele(slot: int, rig_length: float) -> void:
	lele_slot = clampi(slot, 0, LeleBehavior.PROFILES.size()-1)
	lele_rig_length = clampf(rig_length, .5, 2.5)

# Slack is excess leader below the float, not a fictitious increase in pond depth.
func lele_slack() -> float:
	if lele_slot < 0: return 0.0
	return maxf(0.0, lele_rig_length - lele_bottom)

func lele_take_speed() -> float:
	return clampf(.85 * fish_power, .55, 1.25)

func lele_bite_delay() -> float:
	return 0.0 if lele_slack() <= PondDepth.PLUMB_TOLERANCE else lele_slack() / lele_take_speed()

func lele_remaining_slack() -> float:
	if lele_slot < 0: return 0.0
	if phase == "bite":
		return maxf(0.0, lele_slack() - elapsed * lele_take_speed())
	if phase in ["settle","wait","approach","taste"]:
		return lele_slack()
	return 0.0

func lele_leader_bow() -> float:
	return PondDepth.curve_bow(bob.distance_to(hook),lele_remaining_slack())

func lele_signal() -> float:
	if lele_slot < 0 or lele_slack() <= PondDepth.PLUMB_TOLERANCE: return 1.0
	if phase == "bite":
		return smoothstep(0.0,.15,maxf(0.0,elapsed-lele_bite_delay()))
	return exp(-lele_slack()*4.0)

func change_lele_depth(amount: float) -> void:
	if lele_slot >= 0 and phase == "ready":
		lele_rig_length = clampf(snappedf(lele_rig_length + amount,.01),.5,2.5)

func fight_floor() -> float:
	return -PondDepth.depth_at(Vector2(fish.x, -fish.z)) + .10 if lele_slot >= 0 else -1.7

func active_leader() -> float:
	return lele_rig_length if lele_slot >= 0 else LEADER

func bait_hook_at(float_position: Vector3) -> Vector3:
	var p := float_position - Vector3.UP * active_leader()
	if lele_slot >= 0:
		p.y = maxf(p.y, -lele_bottom)
	return p

func _init() -> void:
	rng.randomize()
	current = Vector3(rng.randf_range(-0.035,0.035), 0, rng.randf_range(-0.023,0.023))

func set_phase(p: String) -> void:
	phase = p
	elapsed = 0.0

func reset() -> void:
	set_phase("ready")
	goal_id=landed%3
	result = ""
	result_tip = ""
	result_ok = false
	power = 0
	tension = 0
	reel = 0
	reel_rate = 0
	payout_rate = 0
	rod_lift = 0
	rod_side = 0
	bend = 0
	payout = false
	fish_visible = false
	line_length = 2.8
	float_tilt = Vector2.ZERO

func spot_name(p: Vector3) -> String:
	if p.z > -5.5:
		return "Tepi"
	if p.x < -2.4:
		return "Teduh"
	return "Tengah"

func goal_label() -> String:
	match goal_id:
		0:
			return "Jatuhkan umpan dekat bidikan"
		1:
			return "Biarkan drag bekerja saat ikan lari"
		_:
			return "Jaga tekanan aman selama fight"

func change_drag(amount: int) -> void:
	if phase in ["ready","charging","fight"]:
		drag_setting = clampi(drag_setting + amount, 0, DRAGS.size()-1)

func set_aim(p: Vector3) -> void:
	if phase not in ["ready", "charging"]:
		return
	aim = Vector3(clampf(p.x, -6.8, 6.8), 0.0, clampf(p.z, -16.0, -3.0))

func update_rod(dt: float) -> void:
	var direction_x := aim.x * .08 + rod_side * .63
	if phase == "fight":
		# Aim neutral rod slightly toward the hooked fish. Player can add side pressure.
		direction_x = clampf((fish.x - BASE.x) / maxf(2.0, absf(fish.z-BASE.z)), -0.7,0.7)*0.52 + rod_side*0.83
	var dir := Vector3(direction_x, 0, -1).normalized()
	var elevation := 0.24 + 0.79 * rod_lift
	if phase == "charging":
		elevation += 0.62 * power
	if phase == "casting":
		elevation += (0.48 + .48*power) * exp(-elapsed * 6.0) - (0.16+.20*power) * sin(minf(elapsed * 8.0, PI))
	var target_bend := clampf(tension / BREAK_LOAD, 0, 1.02)
	if phase in ["casting","charging"]:
		target_bend += power * 0.24
	bend = lerpf(bend, target_bend, minf(dt * 14, 1.0))
	# Strong load pulls the tip down and toward the fish, not along a fixed vertical axis.
	var loaded := Vector3.ZERO
	if phase == "fight":
		var pull := (fish-BASE).normalized()
		loaded = pull * bend * 0.43
		loaded.y -= bend * 0.60
	else:
		loaded = Vector3(0,-bend*.65,-bend*.10)
	rod_tip = BASE + dir * (2.15 * cos(elevation) - bend * .16) + Vector3.UP * (2.15 * sin(elevation)) + loaded

func ideal_power() -> float:
	return clampf(((aim - BASE).length() - 2.0) / 15.0, 0.27, 1.0)

func predict_landing(strength: float) -> Vector3:
	var needed := (aim - BASE).length()
	var ideal := ideal_power()
	var distance := clampf(needed * (0.52 + 0.48 * clampf(strength,0.12,1.0) / ideal), 2.9, 16.7)
	var flat := Vector3(aim.x - BASE.x, 0, aim.z - BASE.z).normalized()
	var landing := BASE + flat * distance
	landing.y = 0
	landing.x = clampf(landing.x, -7.6, 7.6)
	landing.z = clampf(landing.z, -17.4, -2.8)
	return landing

func pick_profile() -> void:
	if lele_slot >= 0:
		challenge_pattern.clear()
		profile_id = lele_slot % Profiles.DATA.size()
		profile = Profiles.DATA[profile_id].duplicate(true)
		var selected: Dictionary = LeleBehavior.PROFILES[lele_slot]
		for key in ["name", "power", "endurance", "moves"]:
			profile[key] = selected[key]
		var bounds: Vector2 = selected.weight
		fish_weight = snappedf(rng.randf_range(bounds.x, bounds.y), .01)
		weight_force = sqrt(fish_weight / .85)
		fish_power = float(profile.power) * lerpf(1.0, weight_force, .72)
		lele_pattern = LeleBehavior.choose_pattern(rng, lele_recent, false, false)
		lele_recent.append(lele_pattern)
		while lele_recent.size() > 2:
			lele_recent.pop_front()
		false_taste_cycles = 0
		move_bag.clear()
		final_surge = false
		return
	if not challenge_profile.is_empty():
		profile_id = int(challenge_profile.base_id)
		profile = Profiles.DATA[profile_id].duplicate(true)
		for key in ["name","taste","nips","power","endurance","run","rest","moves"]:
			profile[key] = challenge_profile[key]
		challenge_pattern = NilaChallengePatterns.choose_pattern(
			int(challenge_profile.get("slot_index",0)), rng, challenge_pattern_history)
		challenge_pattern_history.append(String(challenge_pattern.id))
		while challenge_pattern_history.size() > 2:
			challenge_pattern_history.pop_front()
		var bounds: Vector2 = challenge_profile.weight
		fish_weight = snappedf(rng.randf_range(bounds.x,bounds.y),.01)
		weight_force = sqrt(fish_weight / .85)
		fish_power = float(profile.power) * rng.randf_range(.94,1.06) * lerpf(1.0,weight_force,.72)
		false_taste_cycles = maxi(int(challenge_profile.false_cycles),int(challenge_pattern.false_cycles))
		move_bag.clear()
		final_surge = false
		return
	challenge_pattern.clear()
	if bag.is_empty():
		bag.assign([0,1,2,3])
	profile_id = bag.pop_at(rng.randi_range(0,bag.size()-1))
	profile = Profiles.DATA[profile_id]
	fish_weight = snappedf(rng.randf_range(0.40,1.55) + (rng.randf_range(.0,.46) if rng.randf()<.14 else 0.0), .01)
	weight_force = sqrt(fish_weight / .85)
	# Overlapping individual strength makes a light fish capable of a strong run.
	fish_power = float(profile.power) * rng.randf_range(.83,1.18) * lerpf(1.0,weight_force,.72)
	move_bag.clear()
	final_surge = false

func cast(strength: float) -> void:
	if phase not in ["ready", "charging"]:
		return
	casts += 1
	goal_id = landed % 3
	goal_met = false
	power = clampf(strength, 0.12, 1.0)
	target_landing = predict_landing(power)
	if lele_slot >= 0:
		lele_bottom = PondDepth.depth_at(Vector2(target_landing.x, -target_landing.z))
	spot = spot_name(target_landing)
	cast_error = Vector2(aim.x-target_landing.x, aim.z-target_landing.z).length()
	flight_origin = rod_tip
	var travel := flight_origin.distance_to(target_landing)
	var flight := clampf(0.56 + travel * 0.078, 0.75, 1.85)
	flight_velocity = (target_landing - flight_origin + Vector3.UP * (0.5 * GRAVITY * flight * flight)) / flight
	bob = flight_origin
	hook = bob - Vector3.UP * 0.19
	line_length = 1.2
	fish_visible = false
	pick_profile()
	# Nearby shade fish sample earlier; over-powered splashes lengthen the search.
	var spot_delay := 0.0 if spot=="Teduh" else (0.7 if spot=="Tepi" else 1.4)
	wait_time = rng.randf_range(1.6,5.0) + spot_delay + maxf(0.0, power - ideal_power() - .08) * 5.0
	if lele_slot >= 0:
		wait_time /= maxf(.2, LeleBehavior.attraction(lele_bottom, lele_rig_length, 0.0, .8))
	taste_time = rng.randf_range(profile.taste[0],profile.taste[1])
	taste_centers.clear()
	if not challenge_pattern.is_empty():
		for center in challenge_pattern.centers:
			taste_centers.append(taste_time * float(center) * rng.randf_range(.94,1.06))
	else:
		for i in range(int(profile.nips)):
			taste_centers.append(taste_time*(float(i)+rng.randf_range(.22,.68))/float(profile.nips))
	var windows := [Vector2(1.35,2.15), Vector2(1.9,2.8), Vector2(1.1,1.8), Vector2(.85,1.45)]
	var window: Vector2 = windows[profile_id] if challenge_profile.is_empty() else challenge_profile.window
	bite_time = rng.randf_range(window.x,window.y)
	bite_side = -1.0 if rng.randf()<.5 else 1.0
	fish = target_landing + Vector3(rng.randf_range(-1.6,1.6), -0.77, rng.randf_range(-1.9,-1.0))
	fish_velocity = Vector3.ZERO
	fish_heading = Vector3.FORWARD
	water_drift = Vector3.ZERO
	rod_lift = 0
	tension = 0
	payout = false
	payout_rate = 0
	reel_rate = 0
	set_phase("casting")

func can_strike() -> bool:
	return phase == "bite" and elapsed <= bite_time and (lele_slot < 0 or lele_signal() >= .30)

func strike() -> void:
	if can_strike():
		# Cue and acceptance share the exact same state. No hidden startup delay.
		hook_quality = lerpf(.98,.48,smoothstep(.35,.98,elapsed / maxf(bite_time,.1)))
		if lele_slot >= 0:
			# Delay consumes the original mouth-hold window; do not restart its timer.
			hook_quality *= lerpf(.78,1.0,lele_signal())
		fish = hook
		fish_velocity = Vector3(.65*bite_side,-.12,-.5)
		fish_heading = fish_velocity.normalized()
		swim_direction = fish_heading
		stamina = 1.0
		break_time = 0
		slack_time = 0
		line_wear = 0
		fight_elapsed = 0
		safe_seconds = 0
		controlled_runs = 0
		pulled_during_run = 0
		burden = 0
		reel = 0
		tension = 1.5
		fish_visible = true
		rod_lift = .72
		set_phase("fight")
		update_rod(.05)
		line_length = rod_tip.distance_to(fish) + .025
		var opening := "side" if profile_id==2 else ("dive" if profile_id==1 else "run")
		if lele_slot >= 0:
			opening = String(LeleBehavior.PROFILES[lele_slot].moves[0])
		if not challenge_profile.is_empty():
			opening = String(challenge_profile.first_move)
			var pattern_opening := String(challenge_pattern.get("opening",""))
			if not pattern_opening.is_empty() and profile.moves.has(pattern_opening):
				opening = pattern_opening
		begin_move(opening)
	elif phase == "bite" and lele_slot >= 0 and elapsed <= bite_time:
		fail("Sentakan terserap senar kendur.","Pendekkan setelan stopper atau tunggu senar menegang.")
	elif phase in ["wait","taste","approach","settle"]:
		fail("Terlalu awal. Ikan belum membawa umpan.","Bedakan sentakan pendek dan tarikan menetap.")

func fail(why: String, tip: String = "Gunakan petunjuk kambangan dan jaga tekanan senar.") -> void:
	result = why
	result_tip = tip
	result_ok = false
	set_phase("result")
	reel = 0
	reel_rate = 0
	payout_rate = 0
	payout = false
	tension = 0
	fish_visible = false

func water_y(p: Vector3) -> float:
	return 0.013 * sin(p.x * 3.1 + clock * 1.7) + 0.008 * sin(p.z * 4.2 - clock * 2.2)

func move_fish(to: Vector3, speed: float, dt: float) -> void:
	var desired := (to - fish).normalized() * speed
	fish_velocity = fish_velocity.lerp(desired, minf(dt * 2.5, 1.0))
	fish += fish_velocity * dt
	if fish_velocity.length() > .05:
		fish_heading = fish_heading.lerp(fish_velocity.normalized(), minf(dt * 7, 1.0)).normalized()

func begin_move(mode: String) -> void:
	previous_mode = fight_mode
	fight_mode = mode
	move_age = 0.0
	var away := Vector3(fish.x-BASE.x,0,fish.z-BASE.z).normalized()
	var side := away.cross(Vector3.UP)
	match mode:
		"recover":
			fight_direction = (away*.5 + side*rng.randf_range(-.7,.7) + Vector3.UP*.13).normalized()
			move_duration = rng.randf_range(profile.rest[0],profile.rest[1])
		"toward":
			fight_direction = (-away + side*rng.randf_range(-.2,.2) + Vector3.UP*.18).normalized()
			move_duration = rng.randf_range(.65,1.35)
		"side":
			fight_direction = (side*(-1.0 if rng.randf()<.5 else 1.0)*1.25 + away*.42 + Vector3.DOWN*.08).normalized()
			if absf(fish.x)>5.8 and signf(fight_direction.x)==signf(fish.x):
				fight_direction.x *= -1
			move_duration = rng.randf_range(profile.run[0],profile.run[1])
		"dive":
			fight_direction = (away*.63 + Vector3.DOWN*.77 + side*rng.randf_range(-.25,.25)).normalized()
			move_duration = rng.randf_range(profile.run[0],profile.run[1])
		_:
			fight_direction = (away + side*rng.randf_range(-.42,.42) + Vector3.DOWN*.10).normalized()
			move_duration = rng.randf_range(profile.run[0],profile.run[1])
	if stamina<.28:
		move_duration *= .68
	# Prevent repetitive attempts to swim beyond pond boundaries.
	if fish.z < -17.0 and fight_direction.z < 0:
		fight_direction.z *= -0.3
	if fish.y < (fight_floor() + .35 if lele_slot >= 0 else -1.35) and fight_direction.y < 0:
		fight_direction.y = .12
	fight_direction = fight_direction.normalized()

func next_move() -> void:
	if stamina < .29 and fish.z > -3.7 and not final_surge:
		final_surge = true
		begin_move("side")
		move_duration=rng.randf_range(.85,1.35)
		return
	# Give every run a recovery, and give the player readable opportunities.
	if fight_mode in ["run","side","dive"]:
		begin_move("recover")
		return
	if stamina < .25:
		begin_move("recover" if rng.randf()<.73 else "toward")
		return
	if move_bag.is_empty():
		for mode in profile.moves:
			if mode != "recover":
				move_bag.append(mode)
	var index := rng.randi_range(0,move_bag.size()-1)
	var next: String = move_bag.pop_at(index)
	begin_move(next)

func load_hint() -> String:
	if burden > 6.2:
		return "Tarikan berat"
	if burden > 3.6:
		return "Tarikan sedang"
	return "Tarikan ringan"

func ready_to_net() -> bool:
	return phase == "fight" and fish.z > -2.20 and absf(fish.x) < 1.48 and fish.y > -0.45 and stamina < 0.30 and fight_mode in ["recover","toward"] and fish_velocity.length()<1.5

func net() -> void:
	if not ready_to_net():
		return
	landing_start = fish
	net_heading = Vector3(fish_heading.x,0,fish_heading.z).normalized()
	if net_heading.length_squared() < .1:
		net_heading = Vector3.FORWARD
	net_start = fish - net_heading*.20 + Vector3.DOWN*.09
	net_position = net_start
	reel = 0.0
	reel_rate = 0.0
	payout_rate = 0.0
	payout = false
	fish_velocity = Vector3.ZERO
	set_phase("landing")

func update_bite(dt: float) -> void:
	# A different sustained pull for each profile; the first frame already signals a bite.
	var p := clampf(elapsed/(.65 if profile_id==1 else .28),0,1)
	var force := (0.53 + .47*p) * clampf(fish_power,.72,1.46)
	var down := .09 + .09*p
	var speed := .30
	match profile_id:
		0:
			down = .09+.085*p
		1:
			down = .065+.095*p
			speed = .16
		2:
			down = .036+.065*p
			speed = .50
		3:
			down = .135+.12*p
			speed = .46
	if not challenge_profile.is_empty():
		down *= float(challenge_profile.dip) * float(challenge_pattern.get("bite_depth",1.0))
		speed *= float(challenge_pattern.get("bite_speed",1.0))
	if lele_slot >= 0:
		match lele_pattern:
			"direct_take": down *= 1.35
			"slow_pull": down *= lerpf(.35, 1.0, smoothstep(0.0, .9, elapsed))
			"intermittent_pull": down *= .65 + .35 * sin(elapsed * 12.0)
			"side_pull": speed *= 1.65
	var pull_dir := Vector3(bite_side*(1.0 if profile_id==2 else .46),0,-.63).normalized()
	if lele_slot >= 0 and lele_pattern == "side_pull":
		pull_dir = Vector3(bite_side,0,-.25).normalized()
	if not challenge_pattern.is_empty():
		pull_dir = Vector3(bite_side*float(challenge_pattern.get("side_pull",.46)),0,-.63).normalized()
	var signal_strength := lele_signal() if lele_slot >= 0 else 1.0
	var visible_age := maxf(0.0,elapsed-lele_bite_delay()) if lele_slot >= 0 else elapsed
	bite_target = bite_origin + pull_dir * ((0.09 + speed*minf(visible_age,2.2))*signal_strength)
	var lift := 0.0
	if not challenge_pattern.is_empty():
		var lift_time := float(challenge_pattern.get("bite_lift_time",0.0))
		if lift_time > 0.0:
			lift = float(challenge_pattern.get("bite_lift",0.0)) * (1.0-smoothstep(0.0,lift_time,elapsed))
	bob = Vector3(bite_target.x,water_y(bite_target)-down*force*signal_strength+lift,bite_target.z)
	hook = bait_hook_at(bob)+pull_dir*.08
	if lele_slot >= 0:
		hook += pull_dir*minf(lele_slack(), elapsed*lele_take_speed())
	float_tilt = Vector2(-pull_dir.z*.24*force,-pull_dir.x*.64*force)*signal_strength
	tension = lerpf(tension,(.75 + force*1.75)*signal_strength,minf(dt*18,1.0))
	move_fish(hook,.9,dt)
	line_length = rod_tip.distance_to(bob)+bob.distance_to(hook)+.06
	if elapsed > bite_time:
		if lele_slot >= 0 and lele_slack() > .10 and lele_bite_delay() > bite_time*.45:
			fail("Ikan melepas umpan sebelum tanda jelas.","Senar terlalu kendur. Pendekkan setelan stopper.")
		else:
			fail("Ikan melepas umpan. Sentakan terlambat.","Sentak ketika tarikan kambangan mulai bertahan.")

func update_wait(dt: float) -> void:
	water_drift += current * dt
	water_drift = water_drift.limit_length(.74)
	var dip := 0.0
	var lift := 0.0
	var drift := water_drift+Vector3(.018*sin(clock*.9),0,.024*cos(clock*.75))
	if phase=="settle":
		dip=(.045+.065*power)*cos(elapsed*21.0)*exp(-elapsed*4.2)
		if elapsed>.95:
			set_phase("wait")
	elif phase=="wait":
		move_fish(target_landing+water_drift+Vector3(1.15,-.65,-.8),.29,dt)
		if elapsed>wait_time:
			set_phase("approach")
	elif phase=="approach":
		move_fish(hook,.82,dt)
		if fish.distance_to(hook)<.19 or elapsed>3.0:
			set_phase("taste")
	elif phase=="taste":
		for i in range(taste_centers.size()):
			var nip := exp(-pow((elapsed-taste_centers[i])/.085,2))
			var strength := 1.0
			if not challenge_pattern.is_empty() and i < challenge_pattern.strengths.size():
				strength = float(challenge_pattern.strengths[i])
			dip += nip*minf(.065,.026+.012*i) * (1.0 if challenge_profile.is_empty() else float(challenge_profile.nip_scale)) * strength
			if challenge_pattern.is_empty():
				drift.x += bite_side*nip*.045
			else:
				drift.x += bite_side*nip*float(challenge_pattern.get("slide",.045))
				lift += nip*float(challenge_pattern.get("lift",0.0))
		if lele_slot >= 0:
			var transmission := lele_signal()
			dip *= transmission
			lift *= transmission
			drift = water_drift + (drift-water_drift)*transmission
		tension=lerpf(tension,dip*13,minf(dt*21,1.0))
		move_fish(hook+Vector3(.05,-.02,-.04),.30,dt)
		if elapsed>=taste_time:
			if lele_slot >= 0 and lele_pattern in ["contact_only", "take_release"]:
				lele_pattern = LeleBehavior.choose_pattern(rng, lele_recent, false, false)
				lele_recent.append(lele_pattern)
				while lele_recent.size() > 2:
					lele_recent.pop_front()
				wait_time = rng.randf_range(1.4,3.2)
				set_phase("wait")
				return
			if false_taste_cycles > 0 or rng.randf()<.12:
				false_taste_cycles = maxi(0,false_taste_cycles-1)
				wait_time=rng.randf_range(1.4,3.2)
				set_phase("wait")
			else:
				bite_origin=target_landing+drift
				set_phase("bite")
				update_bite(dt)
				return
	bob=Vector3(target_landing.x+drift.x,0,target_landing.z+drift.z)
	bob.y=water_y(bob)-dip+lift
	hook=bait_hook_at(bob)+current*1.9
	float_tilt=Vector2(-dip*1.2+lift*.8,-(drift.x-water_drift.x)*1.4)
	if phase!="taste":
		tension=move_toward(tension,0,dt*2.9)
	line_length=rod_tip.distance_to(bob)+bob.distance_to(hook)+.42*(1-clampf(tension/2,0,1))

func update_fight(dt: float) -> void:
	fight_elapsed += dt
	move_age += dt
	if move_age>=move_duration:
		next_move()
	# Elastic extension and velocity-dependent damping form one shared load.
	var radial := (fish-rod_tip).normalized()
	var distance := rod_tip.distance_to(fish)
	var ext := maxf(0.0,distance-line_length)
	var radial_speed := fish_velocity.dot(radial)
	var raw := maxf(0.0, 22.0*ext + 1.10*radial_speed) if ext>0 else 0.0
	tension = lerpf(tension,raw,minf(dt*18,1.0))
	# The drag clutch pays line out. Winding against a slipping drag wastes
	# mechanical work and leaves less net payout, raising tension and abrasion.
	var drag_limit: float = DRAGS[drag_setting]
	payout_rate = clampf((tension-drag_limit)*.89,0,2.75)
	payout = payout_rate > .075
	reel_rate = reel * 1.02 * clampf(1.0-tension/17.0,.24,1.0)
	line_length += (payout_rate-reel_rate)*dt
	line_length = clampf(line_length,.80,24.0)
	# Fish modes are chosen independently of button presses. Thrust has a smooth attack
	# and release, weight affects acceleration, while profile and individual power vary.
	var active_run := fight_mode in ["run","side","dive"]
	var attack := smoothstep(0.0,.30,move_age)
	var release := smoothstep(0.0,.24,maxf(0.0,move_duration-move_age))
	var target_effort := (.59+.41*attack*release) if active_run else (.22 if fight_mode=="toward" else .09)
	effort = lerpf(effort,target_effort,minf(dt*6,1.0))
	var direction := fight_direction
	if fish.y < (fight_floor() + .45 if lele_slot >= 0 else -1.25) and direction.y<0:
		direction.y=.10
	if fish.z<-18.2 and direction.z<0:
		direction.z=.25
	if absf(fish.x)>7.2 and signf(fish.x)==signf(direction.x):
		direction.x*=-.6
	swim_direction = swim_direction.lerp(direction.normalized(),minf(dt*(2.2+effort*1.7),1.0)).normalized()
	var thrust := (1.0 + 13.0*effort)*fish_power*(.23+.77*stamina)
	if final_surge and fight_mode=="side" and stamina<.30:
		thrust *= 1.48
	var water_resist := -fish_velocity*(1.7 + fish_velocity.length()*.82)
	var force := swim_direction*thrust - radial*tension + water_resist
	# Exhausted fish can be guided to the surface while the rod remains under load.
	if stamina<.36:
		force.y += clampf((-.23-fish.y)*4.0,0,2.6)
	fish_velocity += force / maxf(fish_weight,.37)*dt
	fish_velocity = fish_velocity.limit_length(3.0)
	fish += fish_velocity*dt
	if absf(fish.x)>7.8:
		fish.x=clampf(fish.x,-7.8,7.8)
		fish_velocity.x=0
	if fish.z < -19.0 or fish.z > -.65:
		fish.z=clampf(fish.z,-19.0,-.65)
		fish_velocity.z=0
	var floor_y := fight_floor()
	if fish.y < floor_y or fish.y > -.08:
		fish.y=clampf(fish.y,floor_y,-.08)
		fish_velocity.y=0
	# Head follows swimmer intent during a run, line may pull it backwards during rest.
	var heading := swim_direction if effort>.40 else (fish_velocity.normalized() if fish_velocity.length()>.08 else fish_heading)
	fish_heading=fish_heading.lerp(heading,minf(dt*(2.5+effort*3.5),1)).normalized()
	if fish_heading.length_squared()<.1:
		fish_heading=Vector3.FORWARD
	# Energy falls from exertion and pressure, not an automatic countdown.
	var load := clampf(tension/drag_limit,0,1.35)
	var burn := (.006 + .039*effort*load + .021*load)/float(profile.endurance)
	stamina = clampf(stamina + dt*(.013*(1-clampf(load*2,0,1)) - burn), .04, 1.0)
	var wrong_work := reel_rate*payout_rate
	# Friction at the guide/knot under load is cumulative, with a small safety margin.
	var stress := smoothstep(3.8, BREAK_LOAD, tension)
	line_wear = clampf(line_wear + dt*(wrong_work*.33*stress + maxf(0.0,tension-9.4)*.032),0,1.3)
	burden = lerpf(burden,tension+payout_rate*.7+maxf(0.0,radial_speed)*.35,minf(dt*1.3,1.0))
	if tension>1.0 and tension<8.0:
		safe_seconds += dt
	if payout:
		if reel<.13:
			controlled_runs+=dt
		elif reel>.30:
			pulled_during_run+=dt
	break_time = break_time+dt if tension>BREAK_LOAD else maxf(0.0,break_time-dt*2.0)
	slack_time = slack_time+dt if tension<.28 else maxf(0.0,slack_time-dt*.70)
	# Bobber and hook are one rig. At high load, the line straightens under water.
	bob = fish+(rod_tip-fish).normalized()*active_leader()
	hook = fish
	float_tilt = Vector2(radial.z*.8,-radial.x*.8)
	if break_time>.46:
		fail("Senar putus karena beban berlebihan.","Longgarkan drag dan lepas reel ketika ikan lari.")
	elif line_wear>=1.0 and tension>5.0:
		fail("Senar aus karena tekanan berulang.","Saat drag melepas senar, berhenti menggulung.")
	elif slack_time > 3.8+hook_quality*1.4:
		fail("Kail terlepas. Senar terlalu lama kendur.","Gulung ketika ikan berenang mendekat.")
	elif tension>9.6 and hook_quality<.60 and break_time>.20:
		fail("Kaitan lemah terlepas.","Sentak lebih awal setelah tanda tarikan mantap.")

func step(dt: float) -> void:
	clock += dt
	elapsed += dt
	update_rod(dt)
	match phase:
		"ready","charging":
			bob=rod_tip+Vector3(0,-.32,.02)
			hook=bob-Vector3.UP*.24
			line_length=rod_tip.distance_to(hook)+.035
			float_tilt=Vector2.ZERO
		"casting":
			bob=flight_origin+flight_velocity*elapsed+Vector3.DOWN*(.5*GRAVITY*elapsed*elapsed)
			var flight_dir := (flight_velocity+Vector3.DOWN*GRAVITY*elapsed).normalized()
			hook=bob-flight_dir*.19+Vector3.DOWN*.11
			line_length=rod_tip.distance_to(bob)+bob.distance_to(hook)+.20
			if bob.y<=0 and elapsed>.16:
				bob=target_landing
				hook=bait_hook_at(bob)
				impact_time=clock
				impact_pos=bob
				line_length=rod_tip.distance_to(bob)+(bob.distance_to(hook) if lele_slot >= 0 else LEADER)+.42
				set_phase("settle")
		"settle","wait","approach","taste":
			update_wait(dt)
		"bite":
			update_bite(dt)
		"fight":
			update_fight(dt)
		"landing":
			var into_net := smoothstep(0.0,.70,elapsed)
			var lift := smoothstep(.70,2.35,elapsed)
			net_position = net_start.lerp(Vector3(.13,.65,-.60),lift)
			fish = landing_start.lerp(net_start+net_heading*.20+Vector3.DOWN*.125,into_net)+(net_position-net_start)
			fish_heading = fish_heading.lerp(net_heading,minf(dt*5.0,1.0)).normalized()
			hook=fish
			bob=fish.lerp(rod_tip,.37)
			tension=move_toward(tension,0,dt*5.0)
			line_length=rod_tip.distance_to(bob)+bob.distance_to(hook)+.04+.18*lift
			if elapsed>=2.35:
				landed += 1
				result_ok=true
				result=species_name()
				best_weight=maxf(best_weight,fish_weight)
				match goal_id:
					0:
						goal_met = cast_error <= .70
					1:
						goal_met = controlled_runs > .4 and controlled_runs > pulled_during_run*2.0
					_:
						goal_met = safe_seconds >= fight_elapsed*.60
				result_tip="Bagus! Drag dibiarkan bekerja." if controlled_runs>pulled_during_run and controlled_runs>.4 else ("Kendali senar terjaga." if safe_seconds>fight_elapsed*.60 else "Coba lepas reel lebih cepat saat ikan lari.")
				last_capture={"weight":fish_weight,"profile":profile.name,"spot":spot,"duration":fight_elapsed,"cast_error":cast_error,"safe":safe_seconds,"drag_rest":controlled_runs}
				log.push_front(last_capture)
				if log.size()>12:
					log.pop_back()
				set_phase("result")
