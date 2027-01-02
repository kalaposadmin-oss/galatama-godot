extends SceneTree
const Scene = preload("res://scenes/assets/angler_lapak_test.tscn")
const Arms = preload("res://scripts/arena/study/lapak_arms.gd")
const Sim = preload("res://scripts/fishing_sim.gd")
var errors := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	if not ok:
		errors += 1
		if errors<=12: push_error(label)

func drive(s: FishingSim) -> void:
	if s.phase=="bite" and s.elapsed>.96:
		s.strike()
	if s.phase=="fight":
		s.rod_side=clampf(-s.fish.x*.3,-1,1)
		s.rod_lift=.55
		s.reel=1. if s.tension<6.5 else 0.
		if s.ready_to_net():
			s.net()

func run() -> void:
	var scene := Scene.instantiate()
	root.add_child(scene)
	scene.set_process(false)
	scene.set_physics_process(false)
	var mesh_ids := []
	var triangles := 0
	for item in scene.arms.parts.values():
		mesh_ids.append(item.mesh.get_instance_id())
		if item.mesh is ArrayMesh:
			triangles+=item.mesh.surface_get_arrays(0)[Mesh.ARRAY_INDEX].size()/3
	check(scene.arms.parts.size()==10 and triangles<22000,"Rig mesh budget")
	check(not scene.zoom_camera.get_cull_mask_value(2),"Inset must exclude arms")
	# Verify projected centers across charge/aim extremes, not just mesh validity.
	for aim in [-6.8,0.,6.8]:
		for power in [0.,.5,1.]:
			scene.sim.set_phase("charging")
			scene.sim.set_aim(Vector3(aim,0,-8.))
			scene.sim.power=power
			scene.sim.update_rod(.1)
			scene.update_visuals(.033)
			for piece in ["Grip","Crank","Hand1"]:
				var n: Vector2=scene.camera.unproject_position(scene.arms.parts[piece].global_position)/root.get_visible_rect().size
				check(n.x>.05 and n.x<.95 and n.y>.1 and n.y<.92,"Tackle outside comfortable camera area")
	var coverage := {}
	var results := []
	var poses := 0
	var dt := 1./60.
	for trial in 3:
		scene.mobile_web = trial==2
		scene.crank_angle=0.
		scene.reel_angle=0.
		var baseline := Sim.new()
		scene.sim=Sim.new()
		for s in [baseline,scene.sim]:
			s.rng.seed=722+trial
			s.current=Vector3(.011,0,-.017)
			s.set_aim(Vector3(trial*1.5-1.5,0,-7-trial))
			s.cast(.46+trial*.1)
		for i in 9000:
			for s in [baseline,scene.sim]:
				drive(s)
				s.step(dt)
			# Render on the same cadence as the original mobile scene.
			if i%2==0 or scene.sim.phase=="result":
				scene.update_visuals(2*dt)
				poses+=1
				var rig: Arms = scene.arms
				for arm in 2:
					var upper: Transform3D=rig.parts["Upper%d"%arm].transform
					var lower: Transform3D=rig.parts["Lower%d"%arm].transform
					var hand_frame: Transform3D=rig.parts["Hand%d"%arm].transform
					check(absf(upper.basis.y.length()-Arms.Angler.ARM)<.0002,"Upper length")
					check(absf(lower.basis.y.length()-Arms.Angler.FORE)<.0002,"Forearm length")
					check((upper*Vector3.UP).distance_to(lower.origin)<.0001,"Elbow continuity")
					check((lower*Vector3.UP).distance_to(hand_frame*(Arms.Grip.WRIST_R if arm==0 else Arms.Grip.WRIST_L))<.0001,"Wrist continuity")
				check(rig.parts.Hand0.transform.is_equal_approx(rig.parts.Grip.transform),"Grip contact")
				if rig.net_grasp==0.:
					check(rig.parts.Hand1.position.distance_to(rig.parts.Crank.transform*Arms.Grip.KNOB)<.0001,"Crank contact")
				if scene.net_obj.visible:
					check((rig.net_shaft.transform*Vector3(0,.5,0)).distance_to(scene.net_obj.to_global(Vector3(0,0,.43)))<.0001,"Net shaft contact")
				for item in rig.parts.values():
					check(item.transform.is_finite(),"Finite rig")
			coverage[scene.sim.phase]=true
			for p in baseline.get_property_list():
				if p.usage & PROPERTY_USAGE_SCRIPT_VARIABLE and p.name!="rng":
					check(baseline.get(p.name)==scene.sim.get(p.name),"Gameplay divergence: "+p.name)
			check(baseline.rng.state==scene.sim.rng.state,"RNG divergence")
			if scene.sim.phase=="result":
				results.append(scene.sim.result)
				break
		check(scene.sim.phase=="result","Trial timeout")
	for i in mesh_ids.size():
		check(scene.arms.parts.values()[i].mesh.get_instance_id()==mesh_ids[i],"Geometry reallocated")
	check(coverage.has("landing") and coverage.has("fight") and coverage.has("bite"),"Missing gameplay stages")
	# Test actual normalized touch and mouse handlers; no alternative control path.
	scene.sim.reset()
	var size := root.get_visible_rect().size
	scene.pointer_down(8,size*Vector2(.52,.53))
	scene.pointer_move(8,size*Vector2(.62,.53))
	scene.pointer_up(8,size*Vector2(.62,.53))
	check(scene.active.is_empty() and scene.sim.aim.x>0.,"Aim drag")
	scene.pointer_down(7,size*Vector2(.88,.84))
	check(scene.sim.phase=="charging","Touch charge")
	scene.sim.clock+=.5
	scene.pointer_up(7,size*Vector2(.88,.84))
	check(scene.sim.phase=="casting","Touch cast")
	scene.toggle_pause()
	check(scene.paused,"Pause")
	scene.toggle_pause()
	check(not scene.paused,"Resume")
	print("LAPAK TEST | ",poses," poses | ",triangles," submitted rig triangles excluding shaft | ",coverage.keys()," | ",results," | ",errors," failures")
	scene.free()
	quit(1 if errors else 0)
