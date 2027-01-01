extends Node3D

const TackleFactory = preload("res://scripts/assets/fishing_tackle_factory.gd")

func _ready() -> void:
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

	var floor_mesh := PlaneMesh.new()
	floor_mesh.size = Vector2(10.0, 7.0)
	var floor := MeshInstance3D.new()
	floor.mesh = floor_mesh
	floor.position = Vector3(0.5, -1.55, 0.0)
	var floor_mat := StandardMaterial3D.new()
	floor_mat.albedo_color = Color(0.12, 0.17, 0.14)
	floor_mat.roughness = 0.96
	floor.material_override = floor_mat
	add_child(floor)

	var rig := TackleFactory.create_full_rig()
	add_child(rig)

	var camera := Camera3D.new()
	camera.position = Vector3(2.7, 2.0, 7.8)
	camera.fov = 42.0
	camera.near = 0.04
	camera.far = 50.0
	add_child(camera)
	camera.look_at(Vector3(0.5, -0.45, 0.0), Vector3.UP)
	camera.current = true

	print("GALATAMA asset preview ready: procedural rod, reel, line, hook, float, sinker, bait and landing net.")
