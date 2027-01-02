extends Node3D
## Menu-only composition of the approved training arena's panorama and water.
## No simulation, NPCs, zoom viewport or gameplay controls here.
var camera: Camera3D
var water_material: ShaderMaterial
var elapsed := 0.0
var refresh := 0.0

func _ready() -> void:
	var environment := WorldEnvironment.new()
	environment.environment = Environment.new()
	var e := environment.environment
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(.52,.69,.76)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(.86,.91,.78)
	e.ambient_light_energy = .92
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	add_child(environment)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-51,-32,0)
	sun.light_color = Color(1,.91,.73)
	sun.light_energy = 1.5
	add_child(sun)
	camera = Camera3D.new()
	add_child(camera)
	camera.position = Vector3(0,1.48,1.70)
	camera.look_at(Vector3(0,.20,-7.5))
	camera.fov = 52
	camera.current = true
	var shore := QuadMesh.new()
	shore.size = Vector2(58,19.9)
	var bank := ShaderMaterial.new()
	bank.shader = preload("res://shaders/bank.gdshader")
	bank.set_shader_parameter("shore",preload("res://assets/shore.png"))
	mesh(shore,bank,Vector3(0,9.95,-23))
	var bottom := PlaneMesh.new()
	bottom.size = Vector2(30,24)
	var floor_material := StandardMaterial3D.new()
	floor_material.albedo_color = Color(.105,.21,.16)
	floor_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mesh(bottom,floor_material,Vector3(0,-1.88,-11.45))
	var surface := PlaneMesh.new()
	surface.size = Vector2(30,24)
	water_material = ShaderMaterial.new()
	water_material.shader = preload("res://shaders/pond.gdshader")
	water_material.set_shader_parameter("shore",preload("res://assets/shore.png"))
	water_material.set_shader_parameter("viewer_world",camera.position)
	mesh(surface,water_material,Vector3(0,0,-11.45))
	if OS.has_feature("web") and (OS.has_feature("mobile") or bool(JavaScriptBridge.eval("matchMedia('(pointer: coarse)').matches"))):
		get_viewport().scaling_3d_scale = .7

func mesh(geometry: Mesh, material: Material, pos: Vector3) -> void:
	var item := MeshInstance3D.new()
	item.mesh = geometry
	item.material_override = material
	item.position = pos
	add_child(item)

func _process(dt: float) -> void:
	elapsed += dt
	refresh += dt
	if refresh >= .05:
		refresh = 0.
		water_material.set_shader_parameter("t_sim",elapsed)
