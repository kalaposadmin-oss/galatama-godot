extends Node3D

const TackleFactory = preload("res://scripts/assets/fishing_tackle_factory.gd")
const DetailFactory = preload("res://scripts/assets/fishing_tackle_detail_factory.gd")

func _ready() -> void:
	_setup_environment()
	_setup_floor()
	var rig := TackleFactory.create_full_rig()
	rig.position = Vector3.ZERO
	add_child(rig)
	_add_detail_board()
	_setup_camera()
	print("GALATAMA tackle showcase ready: full rig plus close-up hooks, knot, swivel, snap, sinkers, floats and bait.")

func _setup_environment() -> void:
	var environment := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.045, 0.075, 0.070)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.76, 0.83, 0.73)
	env.ambient_light_energy = 0.85
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.environment = env
	add_child(environment)

	var key_light := DirectionalLight3D.new()
	key_light.rotation_degrees = Vector3(-42.0, -28.0, 0.0)
	key_light.light_color = Color(1.0, 0.91, 0.75)
	key_light.light_energy = 1.35
	add_child(key_light)

	var fill_light := OmniLight3D.new()
	fill_light.position = Vector3(-2.5, 2.2, 2.5)
	fill_light.light_color = Color(0.48, 0.70, 0.65)
	fill_light.light_energy = 0.55
	fill_light.omni_range = 9.0
	add_child(fill_light)

func _setup_floor() -> void:
	var floor_mesh := PlaneMesh.new()
	floor_mesh.size = Vector2(10.0, 7.0)
	var floor := MeshInstance3D.new()
	floor.mesh = floor_mesh
	floor.position = Vector3(0.5, -1.65, 0.0)
	var floor_mat := StandardMaterial3D.new()
	floor_mat.albedo_color = Color(0.12, 0.17, 0.14)
	floor_mat.roughness = 0.96
	floor.material_override = floor_mat
	add_child(floor)

func _add_detail_board() -> void:
	var metal := DetailFactory.mat(Color(0.36, 0.42, 0.40), 0.86, 0.22)
	var dark_metal := DetailFactory.mat(Color(0.16, 0.20, 0.19), 0.78, 0.30)
	var line_mat := DetailFactory.mat(Color(0.72, 0.84, 0.76, 0.78), 0.05, 0.28)
	var lead := DetailFactory.mat(Color(0.27, 0.30, 0.29), 0.76, 0.32)
	var red := DetailFactory.mat(Color(0.91, 0.10, 0.055), 0.04, 0.30)
	var yellow := DetailFactory.mat(Color(1.0, 0.72, 0.10), 0.04, 0.32)
	var float_green := DetailFactory.mat(Color(0.10, 0.27, 0.17), 0.02, 0.42)
	var bait_mat := DetailFactory.mat(Color(0.55, 0.34, 0.14), 0.0, 0.9)

	# Close-up parts are arranged as a second inspection row below the complete rod.
	DetailFactory.create_hook(self, Vector3(-2.55, -1.05, 0.35), 1.12, 0, metal)
	DetailFactory.create_hook(self, Vector3(-1.65, -1.05, 0.35), 0.94, 1, metal)
	DetailFactory.create_hook(self, Vector3(-0.72, -1.05, 0.35), 0.86, 2, dark_metal)
	DetailFactory.create_line_knot(self, Vector3(0.25, -1.00, 0.35), 1.0, line_mat, metal)
	DetailFactory.create_swivel(self, Vector3(1.25, -1.05, 0.35), 1.25, metal)
	DetailFactory.create_snap(self, Vector3(2.15, -1.05, 0.35), 1.05, metal)

	# Weight variants: split shot, olive and pear.
	DetailFactory.create_sinker(self, Vector3(-2.10, -1.48, 0.35), 1.0, 0, lead, metal)
	DetailFactory.create_sinker(self, Vector3(-1.25, -1.48, 0.35), 0.92, 1, lead, metal)
	DetailFactory.create_sinker(self, Vector3(-0.38, -1.48, 0.35), 0.92, 2, lead, metal)

	# Float silhouettes and replaceable bait forms.
	DetailFactory.create_float(self, Vector3(0.75, -1.30, 0.35), 0.85, 0, float_green, red, yellow)
	DetailFactory.create_float(self, Vector3(1.65, -1.30, 0.35), 0.82, 1, red, yellow, red)
	DetailFactory.create_float(self, Vector3(2.55, -1.30, 0.35), 0.80, 2, float_green, red, yellow)
	DetailFactory.create_bait(self, Vector3(3.45, -1.36, 0.35), 0.85, bait_mat)

func _setup_camera() -> void:
	var camera := Camera3D.new()
	camera.position = Vector3(0.25, 3.25, 11.6)
	camera.fov = 48.0
	camera.near = 0.04
	camera.far = 60.0
	add_child(camera)
	camera.look_at(Vector3(0.35, -0.55, 0.0), Vector3.UP)
	camera.current = true
