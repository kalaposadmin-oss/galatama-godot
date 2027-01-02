extends SceneTree

const Scene = preload("res://scenes/training.tscn")
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func check_cadence(game, hz: float, phase: String) -> void:
	game.visual_hz = hz
	game.mobile_web = hz < 60.0
	game.sim.phase = phase
	game.last_visual_phase = phase
	game.visual_elapsed = 0.0
	game._process(0.5/hz)
	check(game.visual_elapsed > 0.4/hz,"Visual update waits for cadence in "+phase)
	game._process(0.5/hz)
	check(game.visual_elapsed < 0.005,"Visual cadence advances at configured rate in "+phase)

func run() -> void:
	var game = Scene.instantiate()
	root.add_child(game)
	game.set_process(false)
	game.set_physics_process(false)
	var mesh_ids := [game.rod.mesh.get_instance_id(),game.line.mesh.get_instance_id(),
		game.leader.mesh.get_instance_id(),game.rod_feed.mesh.get_instance_id()]
	for i in 12:
		game.sim.clock = float(i)/30.0
		game.update_visuals(1.0/30.0)
	var meshes := [game.rod.mesh,game.line.mesh,game.leader.mesh,game.rod_feed.mesh]
	for i in meshes.size():
		check(meshes[i].get_instance_id()==mesh_ids[i],"Dynamic mesh resource reused "+str(i))
		check(meshes[i].get_surface_count()==1,"Dynamic mesh surface valid "+str(i))
	check_cadence(game,30.0,"bite")
	check_cadence(game,30.0,"taste")
	check_cadence(game,30.0,"fight")
	check_cadence(game,60.0,"bite")
	print("VISUAL PACING | ",checks," checks | ",failures," failures")
	game.free()
	quit(1 if failures else 0)
