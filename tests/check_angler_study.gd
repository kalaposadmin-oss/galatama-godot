extends SceneTree
const Scene = preload("res://scenes/assets/angler_showcase.tscn")
const Angler = preload("res://scripts/arena/study/angler.gd")
const Grip = preload("res://scripts/arena/study/grip.gd")
var errors := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, why: String) -> void:
	if ok: return
	errors += 1
	if errors<=8: push_error(why)

func run() -> void:
	var old := Engine.max_fps
	var scene := Scene.instantiate()
	root.add_child(scene)
	await process_frame
	await process_frame
	scene.set_process(false)
	var actor: Angler = scene.actor
	var triangles := 0
	check(actor.parts.size()==13,"Batch count")
	for piece in actor.parts.values():
		var mesh: ArrayMesh = piece.mesh
		check(mesh.get_surface_count()==1 and mesh.get_aabb().is_finite(),"Mesh bounds")
		var data := mesh.surface_get_arrays(0)
		triangles += data[Mesh.ARRAY_INDEX].size()/3
		for p in data[Mesh.ARRAY_VERTEX]: check(p.is_finite(),"Invalid point")
		for n in data[Mesh.ARRAY_NORMAL]: check(n.is_normalized(),"Degenerate normal: "+piece.name)
	check(triangles<46000,"Close-up budget")
	var covered := {}
	var ids := []
	actor.pose(0.)
	var initial := []
	for part in actor.parts.values():
		ids.append(part.mesh.get_instance_id())
		initial.append(part.transform)
	var last := actor.wrists.duplicate()
	for tick in 961:
		actor.pose(tick/60.)
		covered[actor.phase] = true
		for i in 2:
			var top: Transform3D = actor.parts["Upper%d"%i].transform
			var lower: Transform3D = actor.parts["Lower%d"%i].transform
			check(absf(top.basis.y.length()-Angler.ARM)<.0001,"Upper length")
			check(absf(lower.basis.y.length()-Angler.FORE)<.0001,"Forearm length")
			check((top*Vector3.UP).distance_to(lower.origin)<.0001,"Disconnected elbow")
			var joint: Vector3 = actor.parts["Hand%d"%i].transform*(Grip.WRIST_L if i else Grip.WRIST_R)
			check((lower*Vector3.UP).distance_to(joint)<.0001,"Disconnected wrist")
			check(joint.distance_to(last[i])<.052,"Discontinuous motion")
			last[i] = joint
		check(actor.parts.Hand0.transform.is_equal_approx(actor.parts.Rod.transform),"Rod slipped")
		if actor.pickup==0:
			check(actor.parts.Hand1.position.distance_to(actor.parts.Crank.transform*Grip.KNOB)<.0001,"Lost knob")
		elif actor.pickup==1:
			check(actor.parts.Hand1.position.distance_to(actor.parts.Net.position)<.0001,"Lost net")
		for item in actor.parts.values(): check(item.transform.is_finite(),"Invalid transform")
	check(covered.size()==5,"Incomplete action set")
	for i in ids.size():
		var part: MeshInstance3D = actor.parts.values()[i]
		check(part.mesh.get_instance_id()==ids[i],"Rebuilt geometry")
		check(part.transform.is_equal_approx(initial[i]),"Non-looping pose")
	scene.playback.pressed.emit()
	check(not scene.playing,"Pause")
	for i in 5:
		scene.actions[i].pressed.emit()
		check(actor.phase==i,"Action seek")
		for j in 4:
			scene.camera_buttons[j].pressed.emit()
			check(scene.view==j and scene.camera.current and scene.camera.transform.is_finite(),"Camera switch")
			var target: Vector3 = [Vector3(0,.6,.16),actor.parts.Head.position,actor.parts.Crank.position,actor.parts.Rod.position][j]
			check(scene.camera.is_position_in_frustum(target),"Target outside view")
	var drag := InputEventMouseMotion.new()
	drag.button_mask = MOUSE_BUTTON_MASK_LEFT
	drag.relative = Vector2(45,30)
	var old_yaw: float = scene.yaw
	scene._unhandled_input(drag)
	check(scene.yaw!=old_yaw,"Pointer rotation")
	if not ProjectSettings.get_setting("input_devices/pointing/emulate_mouse_from_touch"):
		var touch := InputEventScreenDrag.new()
		touch.relative = -drag.relative
		scene._unhandled_input(touch)
		check(is_equal_approx(scene.yaw,old_yaw),"Touch rotation")
	scene.playback.pressed.emit()
	check(scene.playing,"Resume")
	for b in scene.actions+scene.camera_buttons+[scene.playback]:
		check(root.get_visible_rect().encloses(b.get_global_rect()),"Off-screen control: "+b.text)
	print("ANGLER TEST | 961 poses, 20 camera/action pairs, ",triangles," triangles, ",errors," failures")
	scene.free()
	check(old==Engine.max_fps,"FPS cap not restored")
	quit(1 if errors else 0)
