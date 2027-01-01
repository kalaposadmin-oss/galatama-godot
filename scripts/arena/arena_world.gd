extends Node3D
## Instanced arena geometry; one opaque pond surface, inexpensive bank reflection and baked contact shading.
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
	mesh_types = {"stone":cube,"box":cube,"ball":ball,"cylinder":cylinder}
	var bank := preload("res://assets/arena_bank.webp")
	shape("stone", Vector3(0,-0.54,0),Vector3(102,0.5,84),Color("#8b9b71"))
	shape("box",Vector3(0,-0.2,0),Vector3(37,0.4,24.8),Color("#787970"))
	# Water is separated from solid coping; surface just below the bank.
	var water := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(36.0,18.4)
	water.mesh = plane
	water.position.y = 0.025
	var mat := ShaderMaterial.new()
	mat.shader = Water
	mat.set_shader_parameter("bank",bank)
	water.material_override = mat
	add_child(water)
	for side in [-1,1]:
		shape("box",Vector3(0,0.12,side*9.29),Vector3(37,0.24,0.22),Color("#9c9e8d"))
		shape("box",Vector3(0,0.02,side*12.35),Vector3(37,0.2,0.30),Color("#525c50"))
		shape("box",Vector3(side*18.25,0.05,0),Vector3(0.50,0.34,24.8),Color("#a0a292"))
		for i in range(15):
			var p := Activity.slot_position(i if side == 1 else i+15)
			shape("stone", Vector3(p.x,0.07,side*10.55),Vector3(2.23,0.14,2.15),Color("#e0dfd4") if i%2==0 else Color("#d7d6cc"))
			shape("box",Vector3(p.x+1.17,0.15,side*10.55),Vector3(0.045,0.03,2.12),Color("#d0c9a8"))
			shape("box",Vector3(p.x+.74,0.26,side*9.53),Vector3(0.39,0.24,0.06),Color("#c8ae76") if i==7 and side==1 else Color("#4f5c4c"))
			# Small numbered placards only; no text billboards covering the pond.
			var label := Label3D.new()
			label.text = "%02d" % (i+1 if side==1 else i+16)
			label.font_size = 30
			label.pixel_size = 0.0055
			label.modulate = Color("#eee1ae")
			label.outline_size = 4
			label.position = Vector3(p.x+.74,0.265,side*9.566)
			label.rotation.y = 0 if side==1 else PI
			add_child(label)
			if i==7 and side==1:
				continue
			shape("box",Vector3(p.x+0.72,0.33,side*10.70),Vector3(0.36,0.38,0.52),Color("#4c665b"))
			shape("cylinder",Vector3(p.x-0.65,0.32,side*10.67),Vector3(0.40,0.36,0.40),Color("#b69c66"))
			shape("box",Vector3(p.x,0.33,side*10.35),Vector3(0.48,0.38,0.43),Color("#575b50"))
			shape("box",Vector3(p.x,.525,side*10.35),Vector3(.505,.052,.47),Color("#253631"))
			shape("box",Vector3(p.x+.72,.535,side*10.7),Vector3(.39,.053,.54),Color("#d4d3c3"))
			shape("cylinder",Vector3(p.x-.65,.51,side*10.67),Vector3(.43,.036,.43),Color("#decfa8"))
			shape("cylinder",Vector3(p.x-.65,.532,side*10.67),Vector3(.365,.012,.365),Color("#5c422a"))
		# Long open-sided corrugated shelter, behind casting area.
		for bay in range(5):
			var x := (bay-2)*7.05
			shape("box",Vector3(x,3.12,side*11.61),Vector3(7.12,0.12,3.22),Color("#58665e"),Vector3(side*0.075,0,0))
			shape("box",Vector3(x,2.93,side*12.9),Vector3(7.08,0.12,0.13),Color("#494e49"))
			shape("box",Vector3(x,3.06,side*10.0),Vector3(7.08,0.10,0.13),Color("#b29a6a"))
		for i in range(6):
			for z in [10.95,13.04]:
				shape("box",Vector3((i-2.5)*7.05,1.50,side*z),Vector3(0.11,3.0,0.11),Color("#555d55"))
			shape("box",Vector3((i-2.5)*7.05,2.86,side*11.55),Vector3(0.1,0.10,3.0),Color("#647269"))
		for i in range(31):
			var x := (i-15)*1.175
			shape("box",Vector3(x,3.036,side*11.61),Vector3(.042,.07,3.23),Color("#4a514d"),Vector3(side*.075,0,0))
		for i in range(15):
			shape("box",Vector3((i-7)*2.35,3.014,side*10.09),Vector3(2.32,.18,.05),Color("#385347") if i%2==0 else Color("#344a40"))
			shape("box",Vector3((i-7)*2.35,2.915,side*10.09),Vector3(2.32,.022,.055),Color("#cda663"))
	# Four wide photographic banks surround the 3D venue.
	for i in range(4):
		var wall := MeshInstance3D.new()
		var quad := QuadMesh.new()
		quad.size = Vector2(80.1,26.7)
		wall.mesh = quad
		wall.rotation.y = i*PI*.5
		wall.position = wall.basis.z*(-40.0)+Vector3.UP*11.4
		var backdrop := StandardMaterial3D.new()
		backdrop.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		backdrop.albedo_texture = bank
		backdrop.cull_mode = BaseMaterial3D.CULL_DISABLED
		wall.material_override = backdrop
		add_child(wall)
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
		if kind == "stone":
			var surface := ShaderMaterial.new()
			surface.shader = preload("res://shaders/arena_stone.gdshader")
			surface.set_shader_parameter("atlas",preload("res://assets/arena_atlas.webp"))
			inst.material_override = surface
		inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(inst)
