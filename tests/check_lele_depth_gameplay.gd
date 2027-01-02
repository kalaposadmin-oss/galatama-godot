extends SceneTree
const Sim = preload("res://scripts/fishing_sim.gd")
const Depth = preload("res://systems/fishing/pond_depth.gd")
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)

func cast_case(delta: float, seed_value: int) -> FishingSim:
	var sim := Sim.new()
	sim.rng.seed = seed_value
	sim.current = Vector3.ZERO
	sim.set_aim(Vector3(0,0,-4.0))
	var pos := sim.predict_landing(sim.ideal_power())
	var bottom := Depth.depth_at(Vector2(pos.x,-pos.z))
	sim.configure_lele(0,bottom+delta)
	sim.cast(sim.ideal_power())
	return sim

func enter_bite(sim: FishingSim) -> bool:
	for i in 7200:
		sim.step(1./60.)
		if sim.phase=="bite": return true
		if sim.phase=="result": return false
	return false

func run() -> void:
	for seed_value in [73,195,283,512,627]:
		var ideal := cast_case(0.,seed_value)
		var shallow := cast_case(-.65,seed_value)
		var deep := cast_case(.73,seed_value)
		check(shallow.wait_time>ideal.wait_time*1.3,"Shallow bait takes longer to find")
		check(is_equal_approx(deep.wait_time,ideal.wait_time),"Bottom bait still attracts fish even overdepth")
		check(is_equal_approx(deep.bite_time,ideal.bite_time),"Overdepth must not grant more mouth-hold time")
		check(deep.lele_slack()>.65 and ideal.lele_slack()<.01,"Excess leader follows actual landing depth")
		check(enter_bite(ideal) and enter_bite(deep),"Both depth cases can attract a real take")
		check(ideal.can_strike() and not deep.can_strike(),"Only taut leader signals immediately")
		check(ideal.water_y(ideal.bob)-ideal.bob.y > deep.water_y(deep.bob)-deep.bob.y+.005,"Overdepth float is initially less responsive")
		check(ideal.tension > deep.tension,"Slack absorbs early tension")
		var initial_slack := deep.lele_remaining_slack()
		deep.step(.25)
		check(deep.lele_remaining_slack()<initial_slack and not deep.can_strike(),"Fish takes up slack before cue")
		deep.strike()
		check(deep.phase=="result" and not deep.result_ok and deep.result.contains("kendur"),"Premature strike absorbed by slack")
		ideal.strike()
		check(ideal.phase=="fight","Immediate ideal strike enters fight")
		var delayed := cast_case(.73,seed_value)
		check(enter_bite(delayed),"Delayed case reaches bite")
		while delayed.phase=="bite" and not delayed.can_strike():
			delayed.step(1./60.)
		if delayed.phase=="bite":
			check(delayed.elapsed>=delayed.lele_bite_delay(),"Cue arrives after slack is taken up")
			delayed.strike()
			check(delayed.phase=="fight" and delayed.hook_quality < ideal.hook_quality,"Late transmitted strike is weaker")
		else:
			check(not delayed.result_ok and delayed.elapsed==0.0,"Fish can release before enough signal")
		var nila := Sim.new()
		nila.set_phase("bite")
		nila.bite_time=1.5
		check(nila.can_strike() and nila.lele_remaining_slack()==0.0,"Nila remains immediate and independent")
	var adjustable := cast_case(0.,123)
	var old := adjustable.lele_rig_length
	adjustable.change_lele_depth(.1)
	check(is_equal_approx(adjustable.lele_rig_length,old),"No adjustment during casting")
	adjustable.reset()
	adjustable.change_lele_depth(.1)
	check(absf(adjustable.lele_rig_length-old-.1)<.011,"Stopper changes before casting")
	print("LELE DEPTH GAMEPLAY | ",checks," checks | ",failures," failures")
	quit(1 if failures else 0)
