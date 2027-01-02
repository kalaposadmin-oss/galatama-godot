extends SceneTree
const Arena = preload("res://scenes/assets/galatama_neighbors.tscn")
const Baseline = preload("res://scripts/training.gd")
const Sim = preload("res://scripts/fishing_sim.gd")
const Venue = preload("res://scripts/arena/neighbor_venue.gd")
const Actor = preload("res://scripts/arena/study/angler.gd")
const Controls = preload("res://scripts/arena/neighbor_controls.gd")
var errors := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	if not ok:
		errors+=1
		if errors<=12: push_error(label)

func drive(s: FishingSim) -> void:
	if s.phase=="bite" and s.elapsed>.96:
		s.strike()
	if s.phase=="fight":
		s.rod_side=clampf(-s.fish.x*.3,-1,1)
		s.rod_lift=.55
		s.reel=1. if s.tension<6.5 else 0.
		if s.ready_to_net(): s.net()

func compare(s: FishingSim, b: FishingSim) -> void:
	for p in b.get_property_list():
		if p.usage & PROPERTY_USAGE_SCRIPT_VARIABLE and p.name!="rng":
			check(b.get(p.name)==s.get(p.name),"Gameplay divergence: "+p.name)
	check(b.rng.state==s.rng.state,"RNG divergence")

func run() -> void:
	var base := Baseline.new()
	root.add_child(base)
	base.set_process(false)
	base.set_physics_process(false)
	base.camera.current=false
	var scene := Arena.instantiate()
	root.add_child(scene)
	scene.set_process(false)
	scene.set_physics_process(false)
	check(scene.camera.transform.is_equal_approx(base.camera.transform),"Different original camera")
	check(scene.camera.fov==base.camera.fov and scene.camera.fov==52.,"Different FOV")
	check(scene.handle.visible and scene.get_node_or_null("FirstPersonArms")==null,"Player reintroduced body")
	check(not scene.zoom_camera.get_cull_mask_value(2),"NPC visible in float inset")
	check(scene.venue.marks.size()==30 and scene.neighbors.bots.size()==2,"Incorrect slot or NPC count")
	var labels := {}
	for mark in scene.venue.marks: labels[mark.text]=true
	check(labels.size()==30,"Duplicate lapak labels")
	var first: Actor=scene.neighbors.bots[0].actor
	var second: Actor=scene.neighbors.bots[1].actor
	check(first.position==Venue.slot_center(6) and second.position==Venue.slot_center(8),"Wrong neighbours")
	check(first.rotation.y==second.rotation.y and is_equal_approx(first.rotation.y,PI),"Bots not facing water")
	check(scene.neighbors.bots[0].fish.mesh==scene.fish_obj.mesh_instance.mesh and scene.neighbors.bots[1].fish.mesh==scene.fish_obj.mesh_instance.mesh,"Bot fish mesh not shared")
	check(scene.neighbors.bots[0].fish.material_override!=scene.fish_obj.mat,"Bot animation changes player fish")
	var ids := {}
	var triangles := 0
	for part in first.parts:
		var item: MeshInstance3D=first.parts[part]
		ids[part]=item.mesh.get_instance_id()
		check(item.mesh==second.parts[part].mesh and item.material_override==second.parts[part].material_override,"NPC resources duplicated")
		check(item.layers==2 and second.parts[part].layers==2,"NPC layer")
		triangles+=item.mesh.surface_get_arrays(0)[Mesh.ARRAY_INDEX].size()/3
	check(triangles<=42000,"NPC visual budget")
	var size := root.get_visible_rect().size
	var prior: Transform3D = scene.camera.transform
	for i in 2:
		var pos: Vector2=Controls.BUTTONS[i].get_center()*size/Vector2(1280,720)
		scene.pointer_down(40,pos)
		var bot: Actor=scene.neighbors.bots[i].actor
		var head: Vector3=bot.parts.Head.global_position
		check(scene.look_side==(-1 if i==0 else 1) and not scene.hud.visible,"Glance button")
		check(scene.camera.is_position_in_frustum(head),"Adjacent head not framed")
		check(scene.camera.is_position_in_frustum(bot.parts.Rod.global_position),"Adjacent tackle not framed")
		check(scene.camera.position==prior.origin,"Moved player's eye")
		scene.pointer_up(40,pos)
		scene.pointer_down(40,pos)
		check(scene.look_side==0 and scene.hud.visible and scene.camera.transform.is_equal_approx(prior),"Not restored")
		scene.pointer_up(40,pos)
	# Same aim ray after leaving side view.
	scene.turn_to(-1)
	var hit := size*Vector2(.61,.53)
	scene.pointer_down(5,hit)
	base.pointer_down(5,hit)
	check(scene.look_side==0 and scene.sim.aim==base.sim.aim,"Input/aim not restored")
	scene.pointer_up(5,hit)
	base.pointer_up(5,hit)
	scene.turn_to(1)
	scene.sim.set_phase("bite")
	scene.update_visuals(.033)
	check(scene.look_side==0 and scene.hud.visible,"Bite did not restore fishing camera")
	scene.sim.reset()
	scene.turn_to(-1)
	scene.toggle_pause()
	check(scene.paused and scene.look_side==0 and scene.hud.visible,"Pause not restored")
	scene.toggle_pause()
	var phase_sets := [{},{}]
	var land_seen := [false,false]
	var poses := 0
	var results := []
	var dt := 1./60.
	var covered := {}
	# Compare actual training and arena camera after the same simulated state, then
	# compare the entire simulation and RNG step for 3 complete sessions.
	for trial in 3:
		scene.mobile_web=trial==2
		base.mobile_web=trial==2
		base.sim=Sim.new()
		scene.sim=Sim.new()
		for s in [base.sim,scene.sim]:
			s.rng.seed=722+trial
			s.current=Vector3(.011,0,-.017)
			s.set_aim(Vector3(trial*1.5-1.5,0,-7-trial))
			s.cast(.46+trial*.1)
		for i in 9000:
			for s in [base.sim,scene.sim]:
				drive(s)
				s.step(dt)
			scene.neighbors.step(dt,scene.mobile_web)
			if i%2==0 or scene.sim.phase=="result":
				base.update_visuals(2*dt)
				scene.update_visuals(2*dt)
				poses+=1
				check(scene.camera.transform.is_equal_approx(base.camera.transform),"Camera diverges during play")
				check(scene.handle.transform.is_equal_approx(base.handle.transform),"Player handle diverges")
				for j in 2:
					var bot: Dictionary=scene.neighbors.bots[j]
					var actor: Actor=bot.actor
					phase_sets[j][actor.phase]=true
					land_seen[j]=land_seen[j] or bot.fish.visible
					for part in actor.parts:
						check(actor.parts[part].transform.is_finite(),"Nonfinite bot transform")
						check(actor.parts[part].mesh.get_instance_id()==ids[part],"NPC mesh reallocated")
					var tip: Vector3=actor.to_global(actor.parts.Rod.transform*Actor.Grip.TIP)
					check((bot.segments[0].transform*Vector3(0,-.5,0)).distance_to(tip)<.001,"Detached bot line at tip")
					check((bot.segments[-1].transform*Vector3(0,.5,0)).distance_to(bot.float.position)<.001,"Detached bot line at float")
			compare(scene.sim,base.sim)
			covered[scene.sim.phase]=true
			if scene.sim.phase=="result":
				results.append(scene.sim.result)
				break
		check(scene.sim.phase=="result","Trial timeout")
	check(covered.has("landing") and covered.has("fight"),"Missing gameplay stages")
	for j in 2:
		check(phase_sets[j].size()==5 and land_seen[j] and scene.neighbors.bots[j].cycles>0,"Bot missed animation phase")
	check(scene.neighbors.bots[0].time!=scene.neighbors.bots[1].time,"Bots synchronized")
	print("NEIGHBOR ARENA TEST | 30 slots, 2 bots, ",triangles," triangles per full rig, ",poses,
		" player pose pairs | ",results," | ",phase_sets," | ",errors," failures")
	scene.free()
	base.free()
	quit(1 if errors else 0)
