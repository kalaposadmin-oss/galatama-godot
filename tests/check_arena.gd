extends SceneTree
const Activity = preload("res://scripts/arena/angler_activity.gd")
const Scene = preload("res://scenes/assets/arena_showcase.tscn")
var failures := 0
func _initialize() -> void:
	call_deferred("_run")
func check(ok: bool, desc: String) -> void:
	if not ok:
		failures += 1
		push_error(desc)
func _run() -> void:
	var a := Activity.new(7755)
	var b := Activity.new(7755)
	var seen := {}
	var slots := {}
	var caught := 0
	var lost := 0
	for bot in a.bots:
		slots[bot.slot] = true
	check(a.bots.size()==29 and slots.size()==29 and not slots.has(Activity.PLAYER_SLOT),"29 unique bot slots")
	for tick in range(3000):
		a.step(0.2)
		b.step(0.2)
		for bot in a.bots:
			seen[bot.state] = true
			check(bot.elapsed >= 0.0 and bot.elapsed < bot.duration,"Timer outside bounds")
		check(a.bots == b.bots and a.events == b.events,"Seed repeatability")
		for e in a.events:
			if e.caught:
				caught += 1
				check(e.weight >= 0.28 and e.weight <= 4.8,"Weight outside expected range")
			else:
				lost += 1
		a.events.clear()
		b.events.clear()
	check(seen.size()==7 and caught>0 and lost>0,"Missing activities or outcomes")
	var scene := Scene.instantiate()
	root.add_child(scene)
	await process_frame
	scene.set_process(false)
	scene.anglers.update_bots(scene.sim.bots,scene.camera.position,0.0,true,true)
	check(scene.anglers.meshes.size()==6,"Instancing batch count")
	check(scene.anglers.near_count>0 and scene.anglers.far_count>0,"LOD tiers")
	var instances := 0
	for mm in scene.anglers.meshes.values():
		instances += mm.instance_count
		for i in range(mm.instance_count):
			check(mm.get_instance_transform(i).is_finite(),"Invalid NPC transform")
	check(instances==29*40,"Instance budget")
	scene.anglers.update_bots(scene.sim.bots,scene.camera.position,0.01,true)
	check(scene.anglers.updates==0,"LOD rate limiting")
	scene.toggle_camera()
	check(scene.overview and scene.camera.position.y>15,"Overview camera")
	scene.toggle_camera()
	check(not scene.overview and scene.camera.position.y<2,"First-person camera")
	scene.low = false
	scene.toggle_quality()
	check(scene.low and Engine.max_fps==30,"Mobile FPS cap")
	print("ARENA TEST: 29 bots; 600 simulated seconds; ",caught," caught; ",lost," lost; ",seen.size()," states; ",instances," instanced parts; ",failures," failures")
	quit(1 if failures else 0)
