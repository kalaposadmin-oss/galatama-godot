extends SceneTree
const Scene = preload("res://scenes/assets/fish_species_showcase.tscn")
var failures := 0
func _initialize() -> void:
	call_deferred("_run")
func _check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error(message)
func _run() -> void:
	var scene = Scene.instantiate()
	root.add_child(scene)
	await process_frame
	var count := 0
	for i in range(3):
		scene.select_species(i)
		await process_frame
		var actor = scene.actor
		_check(actor.model is MeshInstance3D,"Missing model")
		if not is_instance_valid(actor.model):
			continue
		var skin: Texture2D = actor.model.material_override.get_shader_parameter("skin")
		_check(skin != null and skin.get_width() >= 1400,"Missing detailed skin")
		var mesh: ArrayMesh = actor.model.mesh
		_check(mesh.get_surface_count() == 1,"Expected single surface per species")
		var arrays := mesh.surface_get_arrays(0)
		var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		_check(vertices.size() > 1000 and indices.size()/3 < 15000,"Geometry budget violation")
		_check(vertices.size() == normals.size(),"Missing normal data")
		for j in range(vertices.size()):
			_check(vertices[j].is_finite() and normals[j].is_finite(),"Nonfinite geometry")
		var bounds := mesh.get_aabb()
		_check(bounds.size.x > 1.0 and bounds.size.y > 0.2 and bounds.size.z > 0.1,"Invalid model bounds")
		# Check body normal against side direction at the first full dorsal/side rings.
		var outward := 0
		var tested := 0
		var uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
		for j in range(vertices.size()):
			_check(uvs[j].is_finite(),"Invalid UV")
			if uvs[j].y >= 0 and absf(vertices[j].z) > 0.05 and absf(vertices[j].y) < 0.025:
				tested += 1
				if normals[j].z*vertices[j].z > 0:
					outward += 1
		_check(tested > 0 and outward > tested*0.8,"Body normals face inwards")
		print(actor.species,": ",vertices.size()," vertices; ",indices.size()/3," triangles; ",bounds.size)
		for size in range(3):
			actor.set_size(size)
			for mode in range(5):
				actor.set_mode(mode)
				for t in [0.0,0.31,1.24,2.59]:
					actor.pose_at(t)
					_check(actor.transform.is_finite(),"Invalid animation transform")
					var mat := actor.model.material_override as ShaderMaterial
					_check(float(mat.get_shader_parameter("amplitude")) >= 0.0,"Invalid amplitude")
				count += 1
		scene._change_zoom(1.2)
		scene._orbit(Vector2(30,20))
		_check(scene.camera.global_transform.is_finite(),"Invalid inspector camera")
	_check(count == 45,"Unexpected configuration count")
	print("BATCH 2 CHECK: ",count," configurations; ",failures," failures")
	quit(1 if failures else 0)
