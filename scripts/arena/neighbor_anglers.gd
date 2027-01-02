extends Node3D
## Two decorative NPCs. The approved study is sampled with separate action clocks.
## No Catch/XP/competition rules and no writes to the player's FishingSim.
const Actor = preload("res://scripts/arena/study/angler.gd")
const Fish = preload("res://scripts/fish_model.gd")
const Venue = preload("res://scripts/arena/neighbor_venue.gd")
const SEGMENTS := 5
const SLOTS := [6,8]
const ACTION_LAYER := 2
var bots: Array[Dictionary] = []
var rng := RandomNumberGenerator.new()
var tick_credit := 0.
var clock := 0.
var updates := 0
var line_mesh := CylinderMesh.new()
var float_mesh := CapsuleMesh.new()
var line_mat := StandardMaterial3D.new()
var float_mat := StandardMaterial3D.new()
var fish_mat: ShaderMaterial

func setup(seed_value: int, fish_source: Fish) -> void:
	rng.seed = seed_value
	line_mesh.top_radius = .0018
	line_mesh.bottom_radius = .0018
	line_mesh.height = 1.
	line_mesh.radial_segments = 4
	line_mesh.rings = 0
	float_mesh.radius = .018
	float_mesh.height = .134
	float_mesh.radial_segments = 8
	float_mesh.rings = 3
	line_mat.albedo_color = Color("#bbbcb0")
	line_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	float_mat.albedo_color = Color("#f6a13c")
	float_mat.roughness = .65
	# Reuse the already generated player fish mesh, with separate decorative material.
	fish_mat = fish_source.mat.duplicate()
	fish_mat.set_shader_parameter("swim_strength",.18)
	for i in 2:
		var actor := Actor.new()
		actor.name = "BotLapak%02d"%(SLOTS[i]+1)
		actor.position = Venue.slot_center(SLOTS[i])
		actor.rotation.y = PI
		if i>0:
			actor.geometry_source = bots[0].actor
		add_child(actor)
		for item in actor.parts.values():
			item.layers = ACTION_LAYER
		var fish := mesh_instance(fish_source.mesh_instance.mesh,fish_mat)
		fish.hide()
		var float_node := mesh_instance(float_mesh,float_mat)
		var segments: Array[MeshInstance3D] = []
		for j in SEGMENTS:
			segments.append(mesh_instance(line_mesh,line_mat))
		bots.append({"actor":actor,"fish":fish,"float":float_node,"segments":segments,
			"time":5.20 if i==0 else 7.65,"wait_rate":rng.randf_range(.075,.18),
			"fight_rate":rng.randf_range(.46,.86),"target_dist":rng.randf_range(4.7,6.7),
			"size":rng.randf_range(.78,1.13),"cycles":0})
	sample_all()

func mesh_instance(mesh: Mesh, mat: Material) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = mat
	node.layers = ACTION_LAYER
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
	return node

func step(delta: float, mobile: bool) -> void:
	# Only transforms are updated. A long suspended frame cannot trigger a catch storm.
	var dt := minf(delta,.20)
	clock += dt
	for bot in bots:
		var t: float = bot.time
		var rate := 1.
		if t>=5.07 and t<5.8: rate = bot.wait_rate
		elif t>=7.55 and t<11.65: rate = bot.fight_rate
		t += dt*rate
		if t>=Actor.PERIOD:
			t -= Actor.PERIOD
			bot.wait_rate = rng.randf_range(.075,.18)
			bot.fight_rate = rng.randf_range(.46,.86)
			bot.target_dist = rng.randf_range(4.7,6.7)
			bot.size = rng.randf_range(.78,1.13)
			bot.cycles += 1
		bot.time = t
	tick_credit += dt
	var period := 1./(15. if mobile else 24.)
	if tick_credit>=period:
		tick_credit = fmod(tick_credit,period)
		sample_all()

func sample_all() -> void:
	updates += 1
	fish_mat.set_shader_parameter("swim_time",clock)
	for bot in bots:
		var actor: Actor = bot.actor
		var t: float = bot.time
		actor.pose(t)
		var tip: Vector3 = actor.to_global(actor.parts.Rod.transform*Actor.Grip.TIP)
		var target := actor.to_global(Vector3(.04,.0,bot.target_dist))
		target.y = .065
		var fly := clampf((t-3.92)/1.15,0.,1.)
		var near_target := actor.to_global(Vector3(.28,0,1.78))
		near_target.y = .06
		if t<3.92:
			target = tip+Vector3.DOWN*.23
		elif t<5.07:
			target = tip.lerp(target,smoothstep(0.,1.,fly))+Vector3.UP*sin(PI*fly)*.38
		elif t>=6.37:
			target = target.lerp(near_target,smoothstep(6.37,12.80,t))
		if t>=5.07 and t<=12.80:
			target.y += .012*sin(clock*3.4+actor.position.x)
			if t>=5.94 and t<6.37: target.y -= .065*sin(PI*(t-5.94)/.43)
		var net_p: Vector3 = actor.to_global(actor.parts.Net.transform*Vector3(0,-.14,.98))
		var landed := t>=13.15 and t<15.30
		var fish: MeshInstance3D = bot.fish
		fish.visible = landed
		if landed:
			fish.look_at_from_position(net_p,net_p+actor.global_basis.x,Vector3.UP)
			fish.scale = Vector3.ONE*bot.size
		if t>12.8 and t<15.3:
			target = near_target.lerp(net_p,smoothstep(12.8,13.35,t))
		elif t>=15.3:
			target = net_p.lerp(tip+Vector3.DOWN*.23,smoothstep(15.30,16.,t))
		bot.float.position = target
		bot.float.visible = not landed
		# A modest gravity sag, tightening when fish is being reeled. Endpoints remain attached.
		var sag := .025 if t>=6.37 and t<12.80 else minf(tip.distance_to(target)*.045,.19)
		var last := tip
		for j in SEGMENTS:
			var u := float(j+1)/SEGMENTS
			var next := tip.lerp(target,u)-Vector3.UP*(sin(PI*u)*sag)
			var axis := next-last
			var across := Vector3.RIGHT.slide(axis.normalized()).normalized()
			if across.length_squared()<.01: across = Vector3.FORWARD.slide(axis.normalized()).normalized()
			bot.segments[j].transform = Transform3D(Basis(across,axis,across.cross(axis.normalized())),last+axis*.5)
			last = next
