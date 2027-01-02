# Reusable close-up components for fishing rigs.
# Native Godot geometry only; no external DCC assets required.
class_name FishingTackleDetailFactory
extends RefCounted

static func mat(color: Color, metallic: float = 0.0, roughness: float = 0.45) -> StandardMaterial3D:
	var result := StandardMaterial3D.new()
	result.albedo_color = color
	result.metallic = metallic
	result.roughness = roughness
	result.cull_mode = BaseMaterial3D.CULL_DISABLED
	return result

static func add_mesh(parent: Node3D, mesh: Mesh, material: Material, position: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	instance.position = position
	parent.add_child(instance)
	return instance

static func rod_between(parent: Node3D, start: Vector3, finish: Vector3, radius_start: float, radius_end: float, material: Material, sides: int = 10) -> MeshInstance3D:
	var delta := finish - start
	if delta.length_squared() < 0.000001:
		return null
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius_end
	mesh.bottom_radius = radius_start
	mesh.height = delta.length()
	mesh.radial_segments = sides
	var instance := add_mesh(parent, mesh, material, (start + finish) * 0.5)
	instance.quaternion = Quaternion(Vector3.UP, delta.normalized())
	return instance

static func ring(parent: Node3D, position: Vector3, radius: float, thickness: float, material: Material, axis: Vector3 = Vector3.FORWARD) -> MeshInstance3D:
	var mesh := TorusMesh.new()
	mesh.inner_radius = maxf(0.0001, radius - thickness)
	mesh.outer_radius = radius + thickness
	mesh.rings = 28
	mesh.ring_segments = 10
	var instance := add_mesh(parent, mesh, material, position)
	instance.quaternion = Quaternion(Vector3.UP, axis.normalized())
	return instance

static func tube_path(parent: Node3D, points: PackedVector3Array, radius: float, material: Material) -> void:
	for index in range(points.size() - 1):
		rod_between(parent, points[index], points[index + 1], radius, radius, material, 8)

static func create_hook(parent: Node3D, origin: Vector3, size: float, style: int, metal: Material) -> Node3D:
	var hook := Node3D.new()
	hook.name = ["NilaHook", "WideGapHook", "StrongBawalHook"][clampi(style, 0, 2)]
	hook.position = origin
	hook.scale = Vector3.ONE * size
	parent.add_child(hook)
	ring(hook, Vector3(0.0, 0.17, 0.0), 0.043, 0.009, metal)
	var points := PackedVector3Array()
	if style == 0:
		points = PackedVector3Array([
			Vector3(0.0, 0.15, 0.0), Vector3(0.0, 0.04, 0.0),
			Vector3(0.005, -0.08, 0.0), Vector3(0.045, -0.16, 0.0),
			Vector3(0.13, -0.17, 0.0), Vector3(0.19, -0.11, 0.0),
			Vector3(0.18, -0.015, 0.0), Vector3(0.145, 0.06, 0.0)
		])
	elif style == 1:
		points = PackedVector3Array([
			Vector3(0.0, 0.15, 0.0), Vector3(0.0, 0.02, 0.0),
			Vector3(0.01, -0.12, 0.0), Vector3(0.07, -0.20, 0.0),
			Vector3(0.18, -0.20, 0.0), Vector3(0.25, -0.12, 0.0),
			Vector3(0.24, -0.005, 0.0), Vector3(0.19, 0.07, 0.0)
		])
	else:
		points = PackedVector3Array([
			Vector3(0.0, 0.15, 0.0), Vector3(0.0, 0.015, 0.0),
			Vector3(0.01, -0.12, 0.0), Vector3(0.075, -0.22, 0.0),
			Vector3(0.20, -0.23, 0.0), Vector3(0.29, -0.15, 0.0),
			Vector3(0.29, -0.035, 0.0), Vector3(0.235, 0.045, 0.0)
		])
	var wire_radius := 0.010 if style < 2 else 0.014
	var curve := Curve3D.new()
	for i in range(points.size()):
		var tangent := (points[mini(i+1, points.size()-1)] - points[maxi(i-1, 0)]) / 6.0
		curve.add_point(points[i], -tangent, tangent)
	curve.bake_interval = 0.009
	var smooth := curve.get_baked_points()
	for i in range(smooth.size()-1):
		var taper_a := lerpf(wire_radius, 0.001, clampf((float(i) / (smooth.size()-1)-0.84)/0.16, 0, 1))
		var taper_b := lerpf(wire_radius, 0.001, clampf((float(i+1) / (smooth.size()-1)-0.84)/0.16, 0, 1))
		rod_between(hook, smooth[i], smooth[i+1], taper_a, taper_b, metal, 10)
	var base := points[points.size()-2].lerp(points[points.size()-1], 0.23)
	rod_between(hook, base, base + Vector3(-0.035, -0.055, 0.0), wire_radius * 0.8, 0.001, metal, 7)
	return hook

static func create_line_knot(parent: Node3D, origin: Vector3, scale_factor: float, line_material: Material, hook_material: Material) -> Node3D:
	var knot := Node3D.new()
	knot.name = "HookEyeLineKnot"
	knot.position = origin
	knot.scale = Vector3.ONE * scale_factor
	parent.add_child(knot)
	# Hook eye and shank, plus a visible tag-end and multiple wraps.
	ring(knot, Vector3.ZERO, 0.060, 0.010, hook_material)
	rod_between(knot, Vector3(0.0, -0.05, 0.0), Vector3(0.0, -0.30, 0.0), 0.014, 0.010, hook_material, 10)
	rod_between(knot, Vector3(0.0, 0.055, 0.0), Vector3(0.0, 0.27, 0.0), 0.0035, 0.0035, line_material, 6)
	var wraps := PackedVector3Array()
	wraps.append(Vector3(0, 0.055, 0))
	wraps.append(Vector3(0.019, -0.025, 0))
	for i in range(81):
		var f := float(i) / 80.0
		var a := TAU * 5.0 * f
		wraps.append(Vector3(cos(a) * 0.019, -0.045 - f * 0.13, sin(a) * 0.019))
	wraps.append(Vector3(0.09, -0.23, 0))
	tube_path(knot, wraps, 0.0035, line_material)
	return knot

static func create_swivel(parent: Node3D, origin: Vector3, scale_factor: float, metal: Material) -> Node3D:
	var swivel := Node3D.new()
	swivel.name = "BarrelSwivel"
	swivel.position = origin
	swivel.scale = Vector3.ONE * scale_factor
	parent.add_child(swivel)
	rod_between(swivel, Vector3(0.0, -0.11, 0.0), Vector3(0.0, 0.11, 0.0), 0.026, 0.026, metal, 12)
	ring(swivel, Vector3(0.0, 0.15, 0.0), 0.035, 0.009, metal)
	ring(swivel, Vector3(0.0, -0.15, 0.0), 0.035, 0.009, metal)
	return swivel

static func create_snap(parent: Node3D, origin: Vector3, scale_factor: float, metal: Material) -> Node3D:
	var snap := Node3D.new()
	snap.name = "CoastlockSnap"
	snap.position = origin
	snap.scale = Vector3.ONE * scale_factor
	parent.add_child(snap)
	var points := PackedVector3Array([
		Vector3(0.0, 0.17, 0.0), Vector3(-0.07, 0.12, 0.0),
		Vector3(-0.085, -0.04, 0.0), Vector3(0.0, -0.15, 0.0),
		Vector3(0.075, -0.08, 0.0), Vector3(0.055, 0.08, 0.0),
		Vector3(0.0, 0.12, 0.0)
	])
	tube_path(snap, points, 0.009, metal)
	ring(snap, Vector3(0.0, 0.19, 0.0), 0.032, 0.008, metal)
	return snap

static func create_sinker(parent: Node3D, origin: Vector3, scale_factor: float, shape: int, lead: Material, eye_material: Material) -> Node3D:
	var weight := Node3D.new()
	weight.name = ["SplitShot", "OliveSinker", "PearSinker"][clampi(shape, 0, 2)]
	weight.position = origin
	weight.scale = Vector3.ONE * scale_factor
	parent.add_child(weight)
	var body := SphereMesh.new()
	body.radial_segments = 24
	body.rings = 12
	var body_node := add_mesh(weight, body, lead)
	if shape == 0:
		body_node.scale = Vector3(0.10, 0.12, 0.09)
	elif shape == 1:
		body_node.scale = Vector3(0.075, 0.18, 0.075)
	else:
		body_node.scale = Vector3(0.11, 0.15, 0.11)
	rod_between(weight, Vector3(0.0, 0.04, 0.0), Vector3(0.0, 0.085, 0.0), 0.012, 0.006, eye_material, 8)
	ring(weight, Vector3(0, 0.10, 0), 0.018, 0.004, eye_material)
	return weight

# Flat-bottom clip-on depth plummet. The hook is held by the spring jaws;
# the base, not a loose hook below it, touches the pond floor.
const DEPTH_PLUMMET_EYE := Vector3(-.035,.1495,0)

static func create_depth_plummet(parent: Node3D, origin: Vector3, scale_factor: float, lead: Material, metal: Material) -> Node3D:
	var plummet := Node3D.new()
	plummet.name = "ClipOnDepthPlummet"
	plummet.position = origin
	plummet.scale = Vector3.ONE * scale_factor
	parent.add_child(plummet)
	var cuff := mat(Color(.32,.20,.13),0,.85)
	rod_between(plummet,Vector3.ZERO,Vector3(0,.018,0),.067,.067,cuff,24)
	rod_between(plummet,Vector3(0,.018,0),Vector3(0,.073,0),.067,.04,lead,24)
	# Raised metal spring clip grips the actual hook bend.
	for side in [-1.,1.]:
		rod_between(plummet,Vector3(side*.019,.063,0),Vector3(side*.008,.100,0),.009,.009,metal,10)
	create_hook(plummet,Vector3(-.035,.09,.025),.35,0,metal)
	return plummet

static func create_float(parent: Node3D, origin: Vector3, scale_factor: float, style: int, body_material: Material, red: Material, yellow: Material) -> Node3D:
	var bobber := Node3D.new()
	bobber.name = ["SlimWaggler", "PearFloat", "SensitiveFloat"][clampi(style, 0, 2)]
	bobber.position = origin
	bobber.scale = Vector3.ONE * scale_factor
	parent.add_child(bobber)
	var body := SphereMesh.new()
	body.radial_segments = 28
	body.rings = 16
	var body_node := add_mesh(bobber, body, body_material)
	if style == 0:
		body_node.scale = Vector3(0.045, 0.19, 0.045)
	elif style == 1:
		body_node.scale = Vector3(0.09, 0.15, 0.09)
	else:
		body_node.scale = Vector3(0.035, 0.13, 0.035)
	rod_between(bobber, Vector3(0.0, 0.055, 0.0), Vector3(0.0, 0.35, 0.0), 0.012, 0.006, red, 10)
	rod_between(bobber, Vector3(0.0, 0.35, 0.0), Vector3(0.0, 0.55, 0.0), 0.006, 0.003, yellow, 8)
	rod_between(bobber, Vector3(0.0, -0.055, 0.0), Vector3(0.0, -0.25, 0.0), 0.008, 0.004, body_material, 8)
	ring(bobber, Vector3(0, -0.251, 0), 0.012, 0.003, yellow)
	return bobber

static func create_bait(parent: Node3D, origin: Vector3, scale_factor: float, bait_material: Material) -> Node3D:
	var bait_root := Node3D.new()
	bait_root.name = "DoughAndPelletBait"
	bait_root.position = origin
	bait_root.scale = Vector3.ONE * scale_factor
	parent.add_child(bait_root)
	var dough := SphereMesh.new()
	dough.radial_segments = 18
	dough.rings = 10
	var dough_node := add_mesh(bait_root, dough, bait_material)
	dough_node.scale = Vector3(0.12, 0.095, 0.10)
	for i in range(3):
		var pellet := SphereMesh.new()
		pellet.radial_segments = 12
		pellet.rings = 8
		var pellet_node := add_mesh(bait_root, pellet, bait_material, Vector3(0.15 + i * 0.075, 0.02 * (i % 2), 0.0))
		pellet_node.scale = Vector3.ONE * 0.045
	return bait_root
