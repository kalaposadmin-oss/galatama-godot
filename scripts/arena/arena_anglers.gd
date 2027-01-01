extends Node3D
## 29 animated NPCs in four shared instanced mesh batches. No per-bot Nodes.
const Activity = preload("res://scripts/arena/angler_activity.gd")
const SKIN := [Color("#b88a65"),Color("#d0a17a"),Color("#997052"),Color("#c59a77")]
const SHIRTS := [Color("#345d61"),Color("#8f754c"),Color("#596a46"),Color("#a26550"),Color("#495865"),Color("#b7b09a"),Color("#4c5552")]
const DARK := Color("#35413f")
const PARTS := {"ball": 6, "box": 3, "tube": 11, "ring": 2}
var meshes: Dictionary = {}
var last_update: PackedFloat32Array
var updates: int = 0
var near_count: int = 0
var mid_count: int = 0
var far_count: int = 0

func setup(count: int) -> void:
	var ball := SphereMesh.new()
	ball.radius = 0.5
	ball.height = 1.0
	ball.radial_segments = 10
	ball.rings = 5
	var box := BoxMesh.new()
	var tube := CylinderMesh.new()
	tube.top_radius = 0.5
	tube.bottom_radius = 0.5
	tube.height = 1.0
	tube.radial_segments = 6
	var ring := TorusMesh.new()
	ring.inner_radius = 0.43
	ring.outer_radius = 0.5
	ring.rings = 12
	ring.ring_segments = 4
	var shapes := {"ball":ball,"box":box,"tube":tube,"ring":ring}
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.roughness = 0.95
	for kind in PARTS:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = shapes[kind]
		mm.instance_count = count * PARTS[kind]
		# Fixed conservative bounds avoid per-frame AABB recomputation.
		mm.custom_aabb = AABB(Vector3(-22,-0.5,-15),Vector3(44,7,30))
		var inst := MultiMeshInstance3D.new()
		inst.multimesh = mm
		inst.material_override = material
		inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(inst)
		meshes[kind] = mm
	last_update.resize(count)
	last_update.fill(-1000.0)

func update_bots(bots: Array[Dictionary], camera_position: Vector3, now: float, low: bool, force := false) -> void:
	near_count = 0
	mid_count = 0
	far_count = 0
	updates = 0
	for i in range(bots.size()):
		var p := Activity.slot_position(bots[i].slot)
		var distance := p.distance_to(camera_position)
		var hz := 3.0 if low else 5.0
		if distance < 8.0:
			hz = 18.0 if low else 30.0
			near_count += 1
		elif distance < 21.0:
			hz = 8.0 if low else 12.0
			mid_count += 1
		else:
			far_count += 1
		if force or now-last_update[i] >= 1.0/hz:
			pose(i,bots[i],now)
			last_update[i] = now
			updates += 1

func put(kind: String, bot_index: int, part: int, p: Vector3, size: Vector3, color: Color, rotation := Basis.IDENTITY) -> void:
	var mm: MultiMesh = meshes[kind]
	var index: int = bot_index*PARTS[kind]+part
	mm.set_instance_transform(index,Transform3D(rotation.scaled_local(size),p))
	mm.set_instance_color(index,color)

func segment(i: int, part: int, a: Vector3, b: Vector3, diameter: float, color: Color) -> void:
	var d := b-a
	var rot := Basis(Quaternion(Vector3.UP,d.normalized())) if d.length_squared() > 0.000001 else Basis.IDENTITY
	put("tube",i,part,(a+b)*0.5,Vector3(diameter,maxf(0.0001,d.length()),diameter),color,rot)

func pose(i: int, bot: Dictionary, now: float) -> void:
	var p := Activity.slot_position(bot.slot)
	var facing := Activity.facing(bot.slot)
	var state: int = bot.state
	var progress := clampf(bot.elapsed/bot.duration,0,1)
	var idle := sin(now*1.5+bot.phase)
	var standing: float = 0.0
	var aim: float = 0.12+idle*0.025
	var swing: float = 0.04*idle
	match state:
		Activity.Activity.BAIT:
			aim = -0.20
			swing = sin(now*4.0+bot.phase)*0.17
		Activity.Activity.CAST:
			standing = sin(progress*PI)*0.35
			aim = 0.14+sin(progress*PI)*1.18
			swing = sin(progress*TAU)*0.28
		Activity.Activity.STRIKE:
			standing = 0.28*sin(progress*PI)
			aim = 0.35+sin(progress*PI)*1.05
		Activity.Activity.FIGHT:
			standing = 0.42
			aim = 0.60+sin(now*3.8+bot.phase)*0.22
			swing = sin(now*2.2+bot.phase)*0.24
		Activity.Activity.LAND:
			standing = 0.44
			aim = 1.12
			swing = 0.12
		Activity.Activity.RESET:
			aim = 0.36
	var skin: Color = SKIN[bot.slot%SKIN.size()]
	var shirt: Color = SHIRTS[bot.slot%SHIRTS.size()]
	var pants := Color("#454c4c").lerp(Color("#72736b"),float(bot.slot%3)/3.0)
	var root := p+Vector3(0,0.0,-facing*0.23)
	var hip := root+Vector3(swing*0.1,0.53+standing,0)
	var chest := hip+Vector3(swing*0.2,0.38,facing*0.06)
	var head := chest+Vector3(0,0.33,facing*0.025)
	put("ball",i,0,chest,Vector3(0.47,0.63,0.31),shirt)
	put("ball",i,1,head,Vector3(0.25,0.29,0.25),skin)
	put("ball",i,2,head+Vector3(0,0.10,-facing*0.02),Vector3(0.28,0.13,0.29),DARK)
	put("box",i,0,head+Vector3(0,0.10,facing*0.135),Vector3(0.24,0.026,0.16),DARK)
	put("box",i,1,hip,Vector3(0.37,0.23,0.29),pants)
	for j in range(2):
		var s := -1.0 if j==0 else 1.0
		var knee := root+Vector3(s*0.14,0.40+standing*0.50,facing*(0.26-standing*0.25))
		var foot := root+Vector3(s*0.14,0.14,facing*0.34)
		segment(i,j*2,hip+Vector3(s*0.14,-0.04,0),knee,0.16,pants)
		segment(i,j*2+1,knee,foot,0.14,pants)
		put("ball",i,j+3,foot+Vector3(0,-0.02,facing*0.05),Vector3(0.17,0.13,0.29),DARK)
		var shoulder := chest+Vector3(s*0.22,0.15,0)
		var grip := chest+Vector3(swing+s*0.14,-0.05+sin(aim)*0.18,facing*0.38)
		var elbow := shoulder.lerp(grip,0.5)+Vector3(s*0.10,-0.12,-facing*0.04)
		segment(i,4+j*2,shoulder,elbow,0.12,shirt)
		segment(i,5+j*2,elbow,grip,0.085,skin)
	var grip := chest+Vector3(swing+0.10,-0.05+sin(aim)*0.18,facing*0.40)
	var dir := Vector3(swing*0.42,sin(aim),facing*cos(aim)).normalized()
	var tip := grip+dir*2.30
	segment(i,8,grip-dir*0.20,tip,0.023,Color("#353c30"))
	var target := p+Vector3(swing*0.7,0.04,facing*4.0)
	if state == Activity.Activity.CAST:
		target = tip.lerp(target,progress)
	elif state == Activity.Activity.LAND:
		target = grip+dir*1.2+Vector3(0,-0.75,0)
	elif state == Activity.Activity.BAIT or state == Activity.Activity.RESET:
		target = tip
	segment(i,9,tip,target,0.007,Color("#c7c9ad"))
	# Inactive fish/float have near-zero size; no separate per-bot scene.
	var size := Vector3(0.20,0.09,0.08) * (0.9+float(bot.weight)*0.2)
	if state != Activity.Activity.LAND:
		size = Vector3.ONE*0.0001
	put("ball",i,5,target,size,Color("#9caa8d"))
	var float_size := Vector3(0.055,0.13,0.055) if state in [Activity.Activity.WAIT,Activity.Activity.STRIKE,Activity.Activity.FIGHT] else Vector3.ONE*0.0001
	put("box",i,2,target,float_size,Color("#df8146"))

	var active_ripple := state in [Activity.Activity.STRIKE,Activity.Activity.FIGHT]
	var ripple_size := (0.25+fmod(now*0.6+bot.phase,0.65)) if active_ripple else 0.0001
	put("ring",i,0,Vector3(target.x,0.037,target.z),Vector3(ripple_size,0.009,ripple_size),Color("#a2b9a5"))
	var land := state == Activity.Activity.LAND
	var hoop := target+Vector3(0,-0.10,0)
	var hoop_size := Vector3(0.46,0.04,0.40) if land else Vector3.ONE*0.0001
	put("ring",i,1,hoop,hoop_size,Color("#6a7461"))
	segment(i,10,grip,hoop if land else grip+Vector3(0,0.0001,0),0.028 if land else 0.0001,DARK)
