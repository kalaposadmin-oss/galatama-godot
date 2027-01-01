extends Node3D
## Instanced arena geometry; one opaque pond surface, no reflections or shadows.
const Activity = preload("res://scripts/arena/angler_activity.gd")
const Water = preload("res://shaders/arena_water.gdshader")
var batches: Dictionary = {}
var mesh_types: Dictionary = {}

func _ready() -> void:
	var cube := BoxMesh.new()
	var ball := SphereMesh.new()
	ball.radius = 0.5
	ball.height = 1.0
	ball.radial_segments = 8
	ball.rings = 4
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = 0.5
	cylinder.bottom_radius = 0.5
	cylinder.height = 1
	cylinder.radial_segments = 8
	mesh_types = {"box":cube,"ball":ball,"cylinder":cylinder}
	var rng := RandomNumberGenerator.new()
	rng.seed = 774
	shape("box", Vector3(0,-0.54,0),Vector3(102,0.5,84),Color("#78816a"))
	shape("box",Vector3(0,-0.2,0),Vector3(37,0.4,24.8),Color("#787970"))
	# Water is separated from solid coping; surface just below the bank.
	var water := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(36.0,18.4)
	water.mesh = plane
	water.position.y = 0.025
	var mat := ShaderMaterial.new()
	mat.shader = Water
	water.material_override = mat
	add_child(water)
	for side in [-1,1]:
		shape("box",Vector3(0,0.12,side*9.29),Vector3(37,0.24,0.22),Color("#9c9e8d"))
		shape("box",Vector3(0,0.02,side*12.35),Vector3(37,0.2,0.30),Color("#525c50"))
		shape("box",Vector3(side*18.25,0.05,0),Vector3(0.50,0.34,24.8),Color("#a0a292"))
		for i in range(15):
			var p := Activity.slot_position(i if side == 1 else i+15)
			shape("box", Vector3(p.x,0.07,side*10.55),Vector3(2.23,0.14,2.15),Color("#99998a") if i%2==0 else Color("#8b8d81"))
			shape("box",Vector3(p.x+1.17,0.15,side*10.55),Vector3(0.045,0.03,2.12),Color("#d0c9a8"))
			shape("box",Vector3(p.x,0.18,side*9.63),Vector3(0.45,0.06,0.32),Color("#c8ae76") if i==7 and side==1 else Color("#4f5c4c"))
			# Small numbered placards only; no text billboards covering the pond.
			var label := Label3D.new()
			label.text = "%02d" % (i+1 if side==1 else i+16)
			label.font_size = 30
			label.pixel_size = 0.008
			label.modulate = Color("#eee1ae")
			label.outline_size = 4
			label.position = Vector3(p.x,0.33,side*9.58)
			label.rotation.y = 0 if side==1 else PI
			add_child(label)
			if i==7 and side==1:
				continue
			shape("box",Vector3(p.x+0.72,0.23,side*10.70),Vector3(0.36,0.38,0.52),Color("#4c665b"))
			shape("cylinder",Vector3(p.x-0.65,0.20,side*10.67),Vector3(0.40,0.36,0.40),Color("#b69c66"))
			shape("box",Vector3(p.x,0.22,side*10.66),Vector3(0.53,0.42,0.48),Color("#575b50"))
		# Long open-sided corrugated shelter, behind casting area.
		for bay in range(5):
			var x := (bay-2)*7.05
			shape("box",Vector3(x,3.12,side*11.61),Vector3(7.12,0.12,3.22),Color("#58665e"),Vector3(-side*0.075,0,0))
			shape("box",Vector3(x,2.93,side*12.9),Vector3(7.08,0.12,0.13),Color("#494e49"))
			shape("box",Vector3(x,3.06,side*10.0),Vector3(7.08,0.10,0.13),Color("#b29a6a"))
		for i in range(6):
			for z in [10.02,13.04]:
				shape("box",Vector3((i-2.5)*7.05,1.50,side*z),Vector3(0.11,3.0,0.11),Color("#555d55"))
			shape("box",Vector3((i-2.5)*7.05,2.86,side*11.55),Vector3(0.1,0.10,3.0),Color("#647269"))
	# Distant green banks, foliage and village walls. No imported textures.
	for i in range(46):
		var side := -1.0 if i%2==0 else 1.0
		var x := rng.randf_range(-41,41)
		var z := side*rng.randf_range(17.0,37.0)
		var h := rng.randf_range(2.5,5.3)
		shape("cylinder",Vector3(x,h*0.38,z),Vector3(0.25,h*0.76,0.25),Color("#77644a"))
		for j in range(3):
			var c := Color("#586f49").lerp(Color("#819259"),rng.randf())
			shape("ball",Vector3(x+(j-1)*0.7,h*0.78+rng.randf_range(-0.35,0.35),z),Vector3(2.4,2.0,2.4),c)
	for side in [-1,1]:
		for i in range(9):
			shape("box",Vector3(side*22.0,0.8,(i-4)*3.6),Vector3(0.32,1.6,3.58),Color("#939887"))
		for i in range(3):
			var p := Vector3(side*(24.0+i*6.0),1.15,side*16.0)
			shape("box",p,Vector3(5,2.3,4),Color("#c3b99d"))
			shape("box",p+Vector3(0,1.55,0),Vector3(5.6,0.18,2.7),Color("#88664f"),Vector3(0.35,0,0))
			shape("box",p+Vector3(0,1.55,2.0),Vector3(5.6,0.18,2.7),Color("#88664f"),Vector3(-0.35,0,0))
	flush()

func shape(kind: String, p: Vector3, size: Vector3, color: Color, rot := Vector3.ZERO) -> void:
	if not batches.has(kind):
		batches[kind] = []
	var basis := Basis.from_euler(rot).scaled_local(size)
	batches[kind].append([Transform3D(basis,p),color])

func flush() -> void:
	for kind in batches:
		var material := StandardMaterial3D.new()
		material.vertex_color_use_as_albedo = true
		material.roughness = 1.0
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = mesh_types[kind]
		mm.instance_count = batches[kind].size()
		for i in range(mm.instance_count):
			mm.set_instance_transform(i,batches[kind][i][0])
			mm.set_instance_color(i,batches[kind][i][1])
		var inst := MultiMeshInstance3D.new()
		inst.multimesh = mm
		inst.material_override = material
		inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(inst)
