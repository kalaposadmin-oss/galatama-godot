extends Node3D
## 29 animated NPCs in shared instanced mesh batches. No per-bot Nodes.
const Activity = preload("res://scripts/arena/angler_activity.gd")
const SKIN := [Color("#b88a65"),Color("#d0a17a"),Color("#997052"),Color("#c59a77")]
const SHIRTS := [Color("#345d61"),Color("#8f754c"),Color("#596a46"),Color("#a26550"),Color("#495865"),Color("#b7b09a"),Color("#4c5552")]
const DARK := Color("#35413f")
const Body = preload("res://scripts/arena/angler_mesh.gd")
const PARTS := {"ball": 17, "box": 2, "tube": 16, "ring": 3, "head":1, "jersey":1}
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
	var shapes := {"ball":ball,"box":box,"tube":tube,"ring":ring,"head":Body.build(true),"jersey":Body.build(false)}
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
		if kind in ["head","jersey"]:
			var fabric := material.duplicate() as StandardMaterial3D
			fabric.albedo_texture = preload("res://assets/arena_atlas.webp")
			fabric.cull_mode = BaseMaterial3D.CULL_DISABLED
			inst.material_override = fabric
		else:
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
	var progress := clampf((bot.elapsed+fmod(now,0.20))/bot.duration,0,1)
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
	var front := Vector3(0,0,facing)
	var turn := Basis(Vector3.UP,PI if facing < 0 else 0.0)
	var root := p-front*.35
	var hip := root+Vector3(0,.63+standing,0)
	var lean := .19+.025*idle
	if state == Activity.Activity.BAIT:
		lean = .46
	elif state == Activity.Activity.FIGHT:
		lean = -.06+sin(now*3.8+bot.phase)*.095
	var body_basis := turn*Basis(Vector3.RIGHT,lean)
	var chest := hip+body_basis.y*.285+Vector3(swing*.21,0,0)
	var neck := chest+body_basis.y*.26
	var head := neck+Vector3.UP*.13+front*.024
	var head_basis := turn*Basis(Vector3.UP,swing*.65)*Basis(Vector3.RIGHT,lean*.55)
	put("jersey",i,0,chest,Vector3(1.0+.04*(bot.slot%4),1,1),Color.WHITE.lerp(shirt,.25),body_basis)
	put("head",i,0,head,Vector3.ONE,Color.WHITE,head_basis)
	segment(i,11,neck-Vector3.UP*.08,head-Vector3.UP*.053-front*.018,.112,skin)
	var cap := DARK.lerp(shirt,.7)
	put("ball",i,0,head+head_basis.y*.091,Vector3(.194,.109,.225),cap,head_basis)
	put("ball",i,1,head+head_basis.y*.055+head_basis.z*.112,Vector3(.19,.018,.14),cap,head_basis)
	put("ball",i,2,hip,Vector3(.38,.226,.32),pants)
	var grip := chest+Vector3(-.075+swing*.65,.005+sin(aim)*.19,0)+front*.42
	var dir := Vector3(swing*.42,sin(aim),facing*cos(aim)).normalized()
	var reel := grip-dir*.085-Vector3.UP*.085
	for j in range(2):
		var side := -1.0 if j==0 else 1.0
		var knee := root+Vector3(side*.158,.585+standing*.24,0)+front*(.415-standing*.43)
		var foot := root+Vector3(side*.18,.211,0)+front*.355
		var thigh := hip+Vector3(side*.099,0,0)
		segment(i,j*2,thigh,knee,.19,pants)
		segment(i,j*2+1,knee,foot,.145,pants)
		put("ball",i,j+3,foot+front*.065,Vector3(.147,.144,.277),DARK)
		put("ball",i,j+6,knee,Vector3(.185,.185,.194),pants)
		put("ball",i,j+8,foot+front*.066-Vector3.UP*.041,Vector3(.142,.047,.275),Color("#706653"))
		var shoulder := chest+body_basis.y*.147+Vector3(side*.183,0,0)
		var hand := grip+dir*.055 if j==0 else reel+Vector3(.064,0,0)
		if state == Activity.Activity.FIGHT and j==1:
			hand += Vector3.UP*.039*sin(now*11)+front*.039*cos(now*11)
		var elbow := shoulder.lerp(hand,.49)+Vector3(side*.091,-.172,0)
		segment(i,4+j*2,shoulder,elbow,.131,Color("#214860"))
		segment(i,5+j*2,elbow,hand,.092,Color("#19354a"))
		put("ball",i,10+j,shoulder,Vector3(.146,.145,.147),Color("#204a61"))
		put("ball",i,12+j,elbow,Vector3(.123,.128,.123),Color("#21445b"))
		put("ball",i,14+j,hand,Vector3(.087,.095,.131),skin,turn)
		segment(i,12+j,elbow.lerp(hand,.78),elbow.lerp(hand,.85),.099,Color("#d7b16c"))
	var tip := grip+dir*2.30
	var mid := grip+dir*1.18
	if state == Activity.Activity.FIGHT:
		tip.y -= .27+.085*sin(now*4)
	segment(i,8,grip-dir*.265,mid,.022,Color("#202a2c"))
	segment(i,14,mid,tip,.012,Color("#263438"))
	segment(i,15,grip-dir*.21,grip+dir*.135,.04,Color("#694531"))
	put("box",i,0,reel+Vector3.UP*.04,Vector3(.032,.096,.034),Color("#272a27"))
	put("box",i,1,reel,Vector3(.076,.058,.098),Color("#a38347"))
	put("ring",i,2,reel+front*.04,Vector3(.088,.12,.088),Color("#daba75"),Basis(Vector3.RIGHT,PI/2))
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
	put("ball",i,16,target,float_size,Color("#df8146"))

	var active_ripple := state in [Activity.Activity.STRIKE,Activity.Activity.FIGHT]
	var ripple_size := (0.25+fmod(now*0.6+bot.phase,0.65)) if active_ripple else 0.0001
	put("ring",i,0,Vector3(target.x,0.037,target.z),Vector3(ripple_size,0.009,ripple_size),Color("#a2b9a5"))
	var land := state == Activity.Activity.LAND
	var hoop := target+Vector3(0,-0.10,0)
	var hoop_size := Vector3(0.46,0.04,0.40) if land else Vector3.ONE*0.0001
	put("ring",i,1,hoop,hoop_size,Color("#6a7461"))
	segment(i,10,grip,hoop if land else grip+Vector3(0,0.0001,0),0.028 if land else 0.0001,DARK)
