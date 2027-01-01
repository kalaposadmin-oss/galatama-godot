# Reusable procedural fishing tackle assets for GALATAMA.
# Built with native Godot meshes; no Blender or external model importer required.
class_name FishingTackleFactory
extends RefCounted

const ROD_DARK := Color(0.055, 0.082, 0.082)
const GRIP_DARK := Color(0.035, 0.043, 0.041)
const METAL := Color(0.34, 0.39, 0.37)
const GOLD := Color(0.78, 0.55, 0.22)
const FLOAT_RED := Color(0.92, 0.13, 0.075)
const FLOAT_YELLOW := Color(0.98, 0.77, 0.12)
const FLOAT_GREEN := Color(0.12, 0.31, 0.19)

static func material(color: Color, metallic: float = 0.0, roughness: float = 0.55) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.metallic = metallic
	mat.roughness = roughness
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	return mat

static func mesh_node(parent: Node3D, mesh: Mesh, mat: Material, position: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = mat
	node.position = position
	parent.add_child(node)
	return node

static func sphere(parent: Node3D, position: Vector3, scale: Vector3, mat: Material, segments: int = 24) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radial_segments = segments
	mesh.rings = maxi(8, int(segments * 0.5))
	mesh.radius = 0.5
	mesh.height = 1.0
	var node := mesh_node(parent, mesh, mat, position)
	node.scale = scale
	return node

static func cylinder_between(parent: Node3D, a: Vector3, b: Vector3, radius_a: float, radius_b: float, mat: Material, sides: int = 16) -> MeshInstance3D:
	var direction := b - a
	if direction.length_squared() < 0.000001:
		return null
	var mesh := CylinderMesh.new()
	mesh.bottom_radius = radius_a
	mesh.top_radius = radius_b
	mesh.height = direction.length()
	mesh.radial_segments = sides
	mesh.rings = 2
	var node := mesh_node(parent, mesh, mat, (a + b) * 0.5)
	node.quaternion = Quaternion(Vector3.UP, direction.normalized())
	return node

static func torus(parent: Node3D, position: Vector3, major_radius: float, minor_radius: float, mat: Material, axis: Vector3 = Vector3.FORWARD) -> MeshInstance3D:
	var mesh := TorusMesh.new()
	mesh.inner_radius = major_radius
	mesh.outer_radius = major_radius + minor_radius
	mesh.rings = 32
	mesh.ring_segments = 10
	var node := mesh_node(parent, mesh, mat, position)
	node.quaternion = Quaternion(Vector3.FORWARD, axis.normalized())
	return node

static func path_tubes(parent: Node3D, points: PackedVector3Array, radius: float, mat: Material, sides: int = 8) -> void:
	for i in range(points.size() - 1):
		cylinder_between(parent, points[i], points[i + 1], radius, radius, mat, sides)

static func make_rod(parent: Node3D, mats: Dictionary) -> Node3D:
	var rod := Node3D.new()
	rod.name = "CarbonSpinningRod"
	parent.add_child(rod)
	# Tapered blank with subtle segment transitions, matching the demo's dark carbon palette.
	var start_x := -2.28
	var end_x := 2.05
	var segments := 28
	for i in range(segments):
		var t0 := float(i) / segments
		var t1 := float(i + 1) / segments
		var x0 := lerpf(start_x, end_x, t0)
		var x1 := lerpf(start_x, end_x, t1)
		var r0 := lerpf(0.040, 0.0045, pow(t0, 0.88))
		var r1 := lerpf(0.040, 0.0045, pow(t1, 0.88))
		cylinder_between(rod, Vector3(x0, 0.0, 0.0), Vector3(x1, 0.0, 0.0), r0, r1, mats.carbon, 12)
	# EVA grip, butt cap, foregrip and trim rings.
	cylinder_between(rod, Vector3(-2.30, 0.0, 0.0), Vector3(-1.48, 0.0, 0.0), 0.070, 0.047, mats.grip, 20)
	cylinder_between(rod, Vector3(-1.48, 0.0, 0.0), Vector3(-1.25, 0.0, 0.0), 0.046, 0.035, mats.carbon, 16)
	cylinder_between(rod, Vector3(-2.34, 0.0, 0.0), Vector3(-2.29, 0.0, 0.0), 0.073, 0.073, mats.gold, 20)
	cylinder_between(rod, Vector3(-1.51, 0.0, 0.0), Vector3(-1.47, 0.0, 0.0), 0.051, 0.051, mats.gold, 20)
	# Reel seat and locking collars.
	cylinder_between(rod, Vector3(-1.16, 0.0, 0.0), Vector3(-0.82, 0.0, 0.0), 0.052, 0.044, mats.metal, 18)
	cylinder_between(rod, Vector3(-1.12, 0.0, 0.0), Vector3(-1.08, 0.0, 0.0), 0.058, 0.058, mats.gold, 20)
	cylinder_between(rod, Vector3(-0.88, 0.0, 0.0), Vector3(-0.84, 0.0, 0.0), 0.050, 0.050, mats.gold, 20)
	# Guide feet and guide rings; large-to-small progression toward the tip.
	var guide_x := [-1.32, -0.72, -0.12, 0.48, 0.98, 1.40, 1.70, 1.89, 2.00]
	for i in range(guide_x.size()):
		var x: float = guide_x[i]
		var radius := lerpf(0.040, 0.009, float(i) / float(guide_x.size() - 1))
		var guide_radius := lerpf(0.070, 0.018, float(i) / float(guide_x.size() - 1))
		var foot_z := 0.0
		cylinder_between(rod, Vector3(x - 0.055, -0.012, foot_z), Vector3(x, -radius - 0.045, foot_z), 0.008, 0.006, mats.metal, 8)
		cylinder_between(rod, Vector3(x, -radius - 0.045, foot_z), Vector3(x + 0.055, -0.012, foot_z), 0.006, 0.008, mats.metal, 8)
		torus(rod, Vector3(x, -radius - 0.045, 0.0), guide_radius, maxf(0.0025, guide_radius * 0.13), mats.metal, Vector3.RIGHT)
		cylinder_between(rod, Vector3(x - 0.024, -0.006, 0.0), Vector3(x + 0.024, -0.006, 0.0), 0.006, 0.006, mats.gold, 8)
	return rod

static func make_reel(parent: Node3D, mats: Dictionary) -> Node3D:
	var reel := Node3D.new()
	reel.name = "SpinningReel"
	reel.position = Vector3(-0.78, -0.29, 0.0)
	parent.add_child(reel)
	# Reel stem and frame.
	cylinder_between(reel, Vector3(0.0, 0.10, 0.0), Vector3(0.0, 0.27, 0.0), 0.026, 0.021, mats.metal, 14)
	cylinder_between(reel, Vector3(0.0, 0.25, 0.0), Vector3(0.20, 0.31, 0.0), 0.021, 0.018, mats.metal, 14)
	sphere(reel, Vector3(0.0, -0.02, 0.0), Vector3(0.25, 0.20, 0.19), mats.carbon)
	# Spool axis runs across Z; spool core and flared lips.
	cylinder_between(reel, Vector3(0.0, -0.08, -0.20), Vector3(0.0, -0.08, 0.20), 0.095, 0.095, mats.metal, 24)
	cylinder_between(reel, Vector3(0.0, -0.08, -0.16), Vector3(0.0, -0.08, 0.16), 0.125, 0.125, mats.spool, 24)
	cylinder_between(reel, Vector3(0.0, -0.08, -0.205), Vector3(0.0, -0.08, -0.175), 0.158, 0.158, mats.gold, 28)
	cylinder_between(reel, Vector3(0.0, -0.08, 0.175), Vector3(0.0, -0.08, 0.205), 0.158, 0.158, mats.gold, 28)
	# Fine line wraps on spool.
	for i in range(7):
		var z := lerpf(-0.145, 0.145, float(i) / 6.0)
		torus(reel, Vector3(0.0, -0.08, z), 0.124, 0.0028, mats.line, Vector3.FORWARD)
	# Bail wire arc and rotor arms.
	var bail_points := PackedVector3Array([
		Vector3(-0.115, 0.035, -0.19), Vector3(-0.19, 0.08, -0.12),
		Vector3(-0.22, 0.10, 0.0), Vector3(-0.19, 0.08, 0.12),
		Vector3(-0.115, 0.035, 0.19)
	])
	path_tubes(reel, bail_points, 0.009, mats.metal, 8)
	cylinder_between(reel, Vector3(-0.115, 0.035, -0.19), Vector3(0.0, -0.02, -0.12), 0.014, 0.011, mats.metal, 10)
	cylinder_between(reel, Vector3(-0.115, 0.035, 0.19), Vector3(0.0, -0.02, 0.12), 0.014, 0.011, mats.metal, 10)
	# Drag knob and crank handle.
	cylinder_between(reel, Vector3(0.0, -0.08, 0.20), Vector3(0.0, -0.08, 0.255), 0.055, 0.043, mats.carbon, 18)
	torus(reel, Vector3(0.0, -0.08, 0.254), 0.035, 0.006, mats.gold, Vector3.FORWARD)
	cylinder_between(reel, Vector3(0.14, -0.04, 0.0), Vector3(0.25, -0.12, 0.0), 0.018, 0.016, mats.metal, 12)
	cylinder_between(reel, Vector3(0.25, -0.12, 0.0), Vector3(0.32, -0.12, 0.0), 0.019, 0.019, mats.metal, 12)
	sphere(reel, Vector3(0.35, -0.12, 0.0), Vector3(0.14, 0.055, 0.06), mats.grip, 20)
	return reel

static func make_hook(parent: Node3D, origin: Vector3, scale_factor: float, metal: Material) -> Node3D:
	var hook := Node3D.new()
	hook.name = "BarbedFishingHook"
	hook.position = origin
	hook.scale = Vector3.ONE * scale_factor
	parent.add_child(hook)
	# Eye, shank, bend, point and barb are distinct visible pieces.
	torus(hook, Vector3(0.0, 0.115, 0.0), 0.034, 0.008, metal, Vector3.FORWARD)
	var shank := PackedVector3Array([
		Vector3(0.0, 0.105, 0.0), Vector3(0.0, 0.025, 0.0),
		Vector3(0.004, -0.055, 0.0), Vector3(0.035, -0.105, 0.0),
		Vector3(0.095, -0.112, 0.0), Vector3(0.132, -0.075, 0.0),
		Vector3(0.125, -0.015, 0.0), Vector3(0.105, 0.035, 0.0)
	])
	path_tubes(hook, shank, 0.009, metal, 8)
	cylinder_between(hook, Vector3(0.067, -0.082, 0.0), Vector3(0.044, -0.045, 0.0), 0.006, 0.002, metal, 8)
	# Tiny flattened barb points outward from the inside of the hook.
	cylinder_between(hook, Vector3(0.067, -0.082, 0.0), Vector3(0.092, -0.052, 0.0), 0.007, 0.0015, metal, 8)
	return hook

static func make_float(parent: Node3D, origin: Vector3, mats: Dictionary) -> Node3D:
	var float_root := Node3D.new()
	float_root.name = "GalatamaFloat"
	float_root.position = origin
	parent.add_child(float_root)
	cylinder_between(float_root, Vector3(0.0, -0.18, 0.0), Vector3(0.0, -0.065, 0.0), 0.009, 0.020, mats.float_base, 12)
	sphere(float_root, Vector3(0.0, -0.025, 0.0), Vector3(0.050, 0.115, 0.050), mats.float_base, 20)
	cylinder_between(float_root, Vector3(0.0, 0.025, 0.0), Vector3(0.0, 0.13, 0.0), 0.020, 0.014, mats.float_yellow, 14)
	cylinder_between(float_root, Vector3(0.0, 0.13, 0.0), Vector3(0.0, 0.245, 0.0), 0.014, 0.009, mats.float_red, 14)
	cylinder_between(float_root, Vector3(0.0, 0.245, 0.0), Vector3(0.0, 0.34, 0.0), 0.009, 0.003, mats.float_red, 10)
	# Painted visibility bands.
	cylinder_between(float_root, Vector3(0.095, 0.045, 0.0), Vector3(0.104, 0.060, 0.0), 0.020, 0.019, mats.float_yellow, 16)
	return float_root

static func make_sinker(parent: Node3D, origin: Vector3, mat: Material) -> Node3D:
	var sinker := Node3D.new()
	sinker.name = "InlineSplitShot"
	sinker.position = origin
	parent.add_child(sinker)
	sphere(sinker, Vector3.ZERO, Vector3(0.065, 0.080, 0.065), mat, 20)
	cylinder_between(sinker, Vector3(0.0, 0.038, 0.0), Vector3(0.0, 0.055, 0.0), 0.008, 0.008, mat, 8)
	return sinker

static func make_net(parent: Node3D, origin: Vector3, mats: Dictionary) -> Node3D:
	var net := Node3D.new()
	net.name = "LandingNet"
	net.position = origin
	parent.add_child(net)
	var rim := torus(net, Vector3(0.0, 0.0, 0.0), 0.33, 0.018, mats.metal, Vector3.UP)
	rim.scale = Vector3(1.0, 1.0, 1.22)
	cylinder_between(net, Vector3(0.0, 0.0, 0.0), Vector3(0.0, -0.92, 0.10), 0.026, 0.018, mats.grip, 16)
	cylinder_between(net, Vector3(0.0, -0.92, 0.10), Vector3(0.0, -1.18, 0.13), 0.020, 0.020, mats.gold, 12)
	# Low-poly conical net bag with a real open mesh silhouette.
	for i in range(20):
		var angle := TAU * float(i) / 20.0
		var next_angle := TAU * float(i + 1) / 20.0
		var rim_point := Vector3(cos(angle) * 0.33, -0.02, sin(angle) * 0.40)
		var next_point := Vector3(cos(next_angle) * 0.33, -0.02, sin(next_angle) * 0.40)
		var mid := Vector3(cos(angle) * 0.17, -0.30, sin(angle) * 0.20)
		var bottom := Vector3(cos(angle) * 0.035, -0.52, sin(angle) * 0.04)
		path_tubes(net, PackedVector3Array([rim_point, mid, bottom]), 0.0022, mats.net, 5)
		path_tubes(net, PackedVector3Array([mid, Vector3(cos(next_angle) * 0.17, -0.30, sin(next_angle) * 0.20)]), 0.0022, mats.net, 5)
		path_tubes(net, PackedVector3Array([bottom, Vector3(cos(next_angle) * 0.035, -0.52, sin(next_angle) * 0.04)]), 0.0022, mats.net, 5)
	return net

static func create_full_rig() -> Node3D:
	var root := Node3D.new()
	root.name = "GalatamaTackleSet"
	var mats := {
		"carbon": material(ROD_DARK, 0.68, 0.28),
		"grip": material(GRIP_DARK, 0.0, 0.92),
		"metal": material(METAL, 0.82, 0.24),
		"gold": material(GOLD, 0.74, 0.25),
		"spool": material(Color(0.18, 0.30, 0.25), 0.45, 0.35),
		"line": material(Color(0.72, 0.82, 0.70), 0.12, 0.38),
		"float_base": material(FLOAT_GREEN, 0.05, 0.38),
		"float_yellow": material(FLOAT_YELLOW, 0.05, 0.32),
		"float_red": material(FLOAT_RED, 0.04, 0.30),
		"net": material(Color(0.18, 0.32, 0.25, 0.78), 0.0, 0.88),
		"bait": material(Color(0.52, 0.31, 0.12), 0.0, 0.94),
		"sinker": material(Color(0.29, 0.31, 0.29), 0.72, 0.34)
	}
	make_rod(root, mats)
	make_reel(root, mats)
	# Main line threads through rod guides to float, leader, sinker and hook.
	var line_points := PackedVector3Array([
		Vector3(2.02, -0.055, 0.0), Vector3(2.16, -0.12, 0.0),
		Vector3(2.30, -0.30, 0.0), Vector3(2.48, -0.54, 0.0),
		Vector3(2.62, -0.82, 0.0), Vector3(2.68, -1.10, 0.0),
		Vector3(2.69, -1.48, 0.0), Vector3(2.69, -1.72, 0.0)
	])
	path_tubes(root, line_points, 0.0035, mats.line, 6)
	# Small line attachment and float body.
	make_float(root, Vector3(2.66, -0.82, 0.0), mats)
	# Leader and split shot.
	cylinder_between(root, Vector3(2.69, -1.18, 0.0), Vector3(2.69, -1.40, 0.0), 0.0025, 0.0025, mats.line, 6)
	make_sinker(root, Vector3(2.69, -1.47, 0.0), mats.sinker)
	make_hook(root, Vector3(2.69, -1.72, 0.0), 0.78, mats.metal)
	# Dough/pellet bait sits on the hook bend; it is intentionally a separate swappable node.
	var bait := sphere(root, Vector3(2.77, -1.83, 0.015), Vector3(0.075, 0.065, 0.065), mats.bait, 18)
	bait.name = "ReplaceableBait"
	# Landing net is a separate reusable component displayed beside the rig.
	make_net(root, Vector3(3.55, -0.05, -0.52), mats)
	return root
