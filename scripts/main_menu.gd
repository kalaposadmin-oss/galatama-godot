extends Node3D

const MenuHUD = preload("res://scripts/main_menu_hud.gd")

var water_material: StandardMaterial3D
var elapsed := 0.0

func _ready() -> void:
	# Legacy isolated asset packs retain their existing fallback.
	if ResourceLoader.exists("res://ui/tutorial/master_pond.gd"):
		add_child(load("res://ui/tutorial/master_pond.gd").new())
	else:
		build_arena()
	var layer := CanvasLayer.new()
	add_child(layer)
	var hud := MenuHUD.new()
	layer.add_child(hud)
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.start_requested.connect(_start_training)
	# Isolated legacy showcase packs omit the school scene by design.
	hud.school_available = ResourceLoader.exists("res://scenes/tutorial/school_menu.tscn")
	hud.school_requested.connect(_open_school)

func _process(delta: float) -> void:
	elapsed += delta
	if is_instance_valid(water_material):
		var shimmer := 0.5 + 0.5 * sin(elapsed * 0.48)
		water_material.emission_energy_multiplier = 0.16 + shimmer * 0.045

func _start_training() -> void:
	get_tree().change_scene_to_file("res://scenes/training.tscn")

func _open_school() -> void:
	get_tree().change_scene_to_file("res://scenes/tutorial/school_menu.tscn")

func make_material(color: Color, metallic: float = 0.0, roughness: float = 0.8) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.metallic = metallic
	mat.roughness = roughness
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	return mat

func make_emissive(color: Color, energy: float = 0.55) -> StandardMaterial3D:
	var mat := make_material(color, 0.0, 0.42)
	mat.emission_enabled = true
	mat.emission = color
	mat.emission_energy_multiplier = energy
	return mat

func add_box(parent: Node3D, pos: Vector3, dimensions: Vector3, mat: Material) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = mat
	node.position = pos
	parent.add_child(node)
	return node

func add_sphere(parent: Node3D, pos: Vector3, dimensions: Vector3, mat: Material) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = 0.5
	mesh.height = 1.0
	mesh.radial_segments = 14
	mesh.rings = 8
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = mat
	node.position = pos
	node.scale = dimensions
	parent.add_child(node)
	return node

func add_cylinder_between(parent: Node3D, a: Vector3, b: Vector3, radius: float, mat: Material, top_radius: float = -1.0) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius if top_radius < 0.0 else top_radius
	mesh.bottom_radius = radius
	mesh.height = a.distance_to(b)
	mesh.radial_segments = 8
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = mat
	node.position = (a + b) * 0.5
	var direction := (b - a).normalized()
	if direction.length_squared() > 0.01:
		node.quaternion = Quaternion(Vector3.UP, direction)
	parent.add_child(node)
	return node

func add_light(pos: Vector3, color: Color, energy: float, range_value: float) -> void:
	var light := OmniLight3D.new()
	light.position = pos
	light.light_color = color
	light.light_energy = energy
	light.omni_range = range_value
	light.shadow_enabled = false
	add_child(light)

func build_arena() -> void:
	var env_node := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.018, 0.044, 0.052)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.32, 0.43, 0.38)
	env.ambient_light_energy = 0.82
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env_node.environment = env
	add_child(env_node)

	var moon := DirectionalLight3D.new()
	moon.rotation_degrees = Vector3(-48.0, -22.0, 0.0)
	moon.light_color = Color(0.43, 0.58, 0.63)
	moon.light_energy = 0.42
	moon.shadow_enabled = false
	add_child(moon)

	var camera := Camera3D.new()
	add_child(camera)
	camera.position = Vector3(0.0, 9.4, 17.6)
	camera.fov = 53.0
	camera.near = 0.1
	camera.far = 90.0
	camera.look_at(Vector3(0.0, 1.05, -1.15), Vector3.UP)
	camera.current = true

	var ground := make_material(Color(0.055, 0.09, 0.075), 0.0, 0.95)
	var concrete := make_material(Color(0.19, 0.23, 0.20), 0.0, 0.92)
	var dark_wood := make_material(Color(0.11, 0.09, 0.065), 0.0, 0.86)
	var timber := make_material(Color(0.29, 0.19, 0.11), 0.0, 0.81)
	var roof_mat := make_material(Color(0.052, 0.105, 0.09), 0.05, 0.78)
	var water_mat := make_material(Color(0.024, 0.115, 0.12), 0.16, 0.25)
	water_mat.emission_enabled = true
	water_mat.emission = Color(0.012, 0.105, 0.095)
	water_mat.emission_energy_multiplier = 0.18
	water_material = water_mat
	var water_mesh := PlaneMesh.new()
	water_mesh.size = Vector2(24.6, 10.5)
	var water := MeshInstance3D.new()
	water.mesh = water_mesh
	water.material_override = water_mat
	water.position = Vector3(0.0, 0.1, -0.75)
	add_child(water)

	add_box(self, Vector3(0.0, -0.55, 0.0), Vector3(29.0, 0.62, 22.0), ground)
	add_box(self, Vector3(0.0, -0.02, 4.62), Vector3(25.5, 0.48, 0.58), concrete)
	add_box(self, Vector3(0.0, -0.02, -6.15), Vector3(25.5, 0.48, 0.58), concrete)
	add_box(self, Vector3(-12.5, -0.02, -0.76), Vector3(0.58, 0.48, 10.75), concrete)
	add_box(self, Vector3(12.5, -0.02, -0.76), Vector3(0.58, 0.48, 10.75), concrete)
	add_box(self, Vector3(0.0, -0.14, 6.0), Vector3(27.0, 0.26, 3.05), dark_wood)
	add_box(self, Vector3(0.0, -0.11, -7.35), Vector3(26.0, 0.3, 1.9), dark_wood)

	# Subtle fixed ripples keep the pond readable without a costly water shader.
	var ripple_mat := make_emissive(Color(0.16, 0.43, 0.35), 0.28)
	for i in range(8):
		var ripple := TorusMesh.new()
		ripple.inner_radius = 0.30 + float(i % 3) * 0.09
		ripple.outer_radius = ripple.inner_radius + 0.012
		ripple.rings = 18
		ripple.ring_segments = 5
		var ring_node := MeshInstance3D.new()
		ring_node.mesh = ripple
		ring_node.material_override = ripple_mat
		ring_node.rotation.x = PI * 0.5
		ring_node.position = Vector3(-9.0 + float(i) * 2.55, 0.125, -4.2 + float(i % 3) * 3.0)
		add_child(ring_node)

	# A covered bank, numbered lapak, and low warm lighting establish galatama order.
	add_box(self, Vector3(0.0, 4.75, 7.45), Vector3(26.0, 0.22, 2.65), roof_mat)
	add_box(self, Vector3(0.0, 4.57, 7.45), Vector3(26.0, 0.12, 2.62), timber)
	for x in [-12.0, -6.0, 0.0, 6.0, 12.0]:
		add_cylinder_between(self, Vector3(x, 0.12, 8.45), Vector3(x, 4.7, 8.45), 0.10, timber)
		add_cylinder_between(self, Vector3(x, 0.12, 6.45), Vector3(x, 4.7, 6.45), 0.08, timber)

	var bulb_mat := make_emissive(Color(1.0, 0.69, 0.32), 1.2)
	add_cylinder_between(self, Vector3(-11.6, 4.26, 5.65), Vector3(11.6, 4.26, 5.65), 0.025, dark_wood)
	for i in range(19):
		var x := -11.0 + float(i) * 1.22
		var dip := 0.25 * (1.0 - absf(x) / 11.0)
		add_cylinder_between(self, Vector3(x, 4.23 - dip, 5.65), Vector3(x, 4.02 - dip, 5.65), 0.012, timber)
		add_sphere(self, Vector3(x, 3.99 - dip, 5.65), Vector3(0.14, 0.18, 0.14), bulb_mat)
	for x in [-9.0, -3.0, 3.0, 9.0]:
		add_light(Vector3(x, 3.7, 5.2), Color(1.0, 0.62, 0.3), 0.75, 7.0)

	var shirt_colors := [Color(0.25, 0.39, 0.31), Color(0.34, 0.28, 0.20), Color(0.20, 0.31, 0.38), Color(0.42, 0.31, 0.18)]
	var skin := make_material(Color(0.46, 0.30, 0.20), 0.0, 0.9)
	var hair := make_material(Color(0.045, 0.052, 0.046), 0.0, 0.95)
	var pants := make_material(Color(0.10, 0.14, 0.16), 0.0, 0.9)
	var rod_mat := make_material(Color(0.10, 0.12, 0.105), 0.28, 0.36)
	for i in range(9):
		var x := -10.0 + float(i) * 2.5
		var shirt := make_material(shirt_colors[i % shirt_colors.size()], 0.0, 0.88)
		# Each lapak has its own seat, angler silhouette, and rod aimed at the water.
		add_box(self, Vector3(x, 0.44, 6.42), Vector3(0.70, 0.15, 0.55), timber)
		add_cylinder_between(self, Vector3(x, 0.33, 6.42), Vector3(x, 0.03, 6.42), 0.045, dark_wood)
		add_box(self, Vector3(x, 1.10, 6.62), Vector3(0.55, 0.70, 0.36), shirt)
		add_sphere(self, Vector3(x, 1.62, 6.56), Vector3(0.40, 0.46, 0.40), skin)
		add_sphere(self, Vector3(x, 1.78, 6.57), Vector3(0.41, 0.22, 0.42), hair)
		add_cylinder_between(self, Vector3(x - 0.15, 0.82, 6.55), Vector3(x - 0.18, 0.35, 6.92), 0.105, pants, 0.08)
		add_cylinder_between(self, Vector3(x + 0.15, 0.82, 6.55), Vector3(x + 0.20, 0.35, 6.92), 0.105, pants, 0.08)
		add_cylinder_between(self, Vector3(x - 0.25, 1.27, 6.56), Vector3(x - 0.13, 1.02, 6.03), 0.075, shirt, 0.058)
		add_cylinder_between(self, Vector3(x + 0.25, 1.27, 6.56), Vector3(x + 0.13, 1.02, 6.03), 0.075, shirt, 0.058)
		add_sphere(self, Vector3(x, 1.01, 6.01), Vector3(0.12, 0.10, 0.12), skin)
		add_cylinder_between(self, Vector3(x, 1.02, 6.0), Vector3(x + (0.10 if i % 2 == 0 else -0.10), 0.58, 2.2 + float(i % 3) * 0.65), 0.025, rod_mat, 0.008)
		add_box(self, Vector3(x, 2.15, 8.25), Vector3(0.72, 0.43, 0.10), roof_mat)
		var sign_glow := make_emissive(Color(0.72, 0.5, 0.22), 0.4)
		add_box(self, Vector3(x, 2.17, 8.185), Vector3(0.48, 0.13, 0.02), sign_glow)

	# Dark tree forms at the far bank create depth while keeping the scene light.
	var foliage := make_material(Color(0.035, 0.095, 0.075), 0.0, 1.0)
	var trunk := make_material(Color(0.11, 0.09, 0.065), 0.0, 0.95)
	for i in range(12):
		var x := -15.0 + float(i) * 2.7
		var z := -9.0 - float(i % 3) * 0.55
		var h := 3.0 + float(i % 4) * 0.55
		add_cylinder_between(self, Vector3(x, 0.1, z), Vector3(x, h * 0.55, z), 0.12, trunk, 0.05)
		add_sphere(self, Vector3(x, h * 0.72, z), Vector3(2.4, h, 2.1), foliage)
