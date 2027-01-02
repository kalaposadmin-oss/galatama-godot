extends SceneTree
const Sim = preload("res://scripts/fishing_sim.gd")
const Encounters = preload("res://resources/tutorial/nila_challenge_profiles.gd")
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func simulate(index: int, seed_value: int, careless: bool = false) -> Dictionary:
	var s := Sim.new()
	s.rng.seed = seed_value
	s.current = Vector3(.011,0,-.017)
	s.challenge_profile = Encounters.slot(index)
	s.set_aim(Vector3(-1.5,0,-7))
	s.cast(s.ideal_power())
	var result := {"caught":false,"weight":s.fish_weight,"name":s.profile.name,"power":s.fish_power,"window":s.bite_time,"nips":s.taste_centers.size(),"taste_rounds":0,"first_move":"","max_tension":0.0,"wear":0.0,"reason":"","duration":0.0}
	var previous := ""
	if careless: s.drag_setting = 2
	for i in 12000:
		if s.phase=="taste" and previous!="taste": result.taste_rounds += 1
		if s.phase=="bite" and s.elapsed>.28:
			s.strike()
			result.first_move = s.fight_mode
		if s.phase=="fight":
			s.rod_side=clampf(-s.fish.x*.3,-1,1)
			s.rod_lift=.55
			s.reel=1.0 if careless or s.tension<6.5 else 0.0
			if s.ready_to_net(): s.net()
			result.max_tension = maxf(result.max_tension,s.tension)
			result.wear = maxf(result.wear,s.line_wear)
		previous = s.phase
		s.step(1./60.)
		if s.phase=="result": break
	result.caught = s.result_ok
	result.reason = s.result
	result.duration = s.fight_elapsed
	return result

func run() -> void:
	var names: Array[String] = []
	var successes: Array[int] = [0,0,0,0,0]
	var heavy_failures := 0
	var easy_failures := 0
	for index in 5:
		for seed_value in [722,723,724,725,726,727,728,729,730,731]:
			var r := simulate(index,seed_value)
			var slot := Encounters.slot(index)
			check(r.name==slot.name and r.weight>=slot.weight.x and r.weight<=slot.weight.y,"Actual encounter weight/name slot "+str(index))
			check(r.window>=slot.window.x and r.window<=slot.window.y and r.nips==slot.nips,"Actual timing and nibble count")
			check(r.first_move==slot.first_move,"Actual first fight mode")
			if index in [1,4]: check(r.taste_rounds>=2,"Cautious fish has actual false taste cycle")
			if r.caught: successes[index] += 1
			if seed_value==722:
				names.append(r.name)
				print("NILA SLOT ",index+1," | ",r)
			if index in [0,2]:
				var bad := simulate(index,seed_value,true)
				if not bad.caught and ("Senar" in bad.reason or "Kaitan" in bad.reason):
					if index==0: easy_failures += 1
					else: heavy_failures += 1
		check(successes[index]>=7,"Reasonable catch rate with appropriate technique")
	check(names.size()==5 and names[0]!=names[1] and names[1]!=names[2] and names[2]!=names[3] and names[3]!=names[4],"Five distinct names")
	check(heavy_failures>easy_failures,"Heavy fish is more dangerous under excessive winding and tight drag")
	# Early action during a false nip still fails through native strike; no free catch.
	var s := Sim.new()
	s.rng.seed=722
	s.challenge_profile=Encounters.slot(1)
	s.cast(s.ideal_power())
	for i in 1200:
		s.step(1./60.)
		if s.phase=="taste": break
	check(s.phase=="taste" and not s.can_strike(),"Nibble is not a valid bite")
	s.strike()
	check(s.phase=="result" and not s.result_ok,"False nip cannot be hooked")
	print("NILA CHALLENGE | ",successes," catches/10 each | careless heavy ",heavy_failures," vs easy ",easy_failures," line failures | ",checks," checks | ",failures," failures")
	quit(1 if failures else 0)
