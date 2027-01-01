extends SceneTree

const SHOWCASE = preload("res://scenes/assets/fishing_tackle_showcase.tscn")
var failures: int = 0

func _initialize() -> void:
	call_deferred("_run")

func _check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error(message)

func _run() -> void:
	var scene = SHOWCASE.instantiate()
	root.add_child(scene)
	await process_frame
	var count := 0
	for category in scene.CATEGORIES:
		var variants := 3 if scene.VARIANTS.has(category) else 1
		for variant in range(variants):
			scene.select_asset(category, variant)
			await process_frame
			var meshes: Array[Node] = scene._model.find_children("*", "MeshInstance3D", true, false)
			_check(not meshes.is_empty(), "%s has no meshes" % category)
			for node in meshes:
				var instance := node as MeshInstance3D
				_check(instance.mesh != null, "%s contains an empty mesh" % category)
				_check(instance.global_transform.is_finite(), "%s has invalid transform" % category)
				_check(instance.get_aabb().size.is_finite(), "%s has invalid mesh bounds" % category)
			var bounds: AABB = scene._bounds(scene._model)
			_check(bounds.size.length() > 0.0, "%s has zero bounds" % category)
			_check(scene._camera.current and scene._camera.size > 0.0, "%s has invalid camera" % category)
			_check(scene._variant == variant and scene._category == category, "Selection mismatch")
			var old_size: float = scene._camera.size
			scene._change_zoom(1.25)
			_check(scene._camera.size < old_size, "Zoom not applied")
			scene._orbit(Vector2(30, 10))
			_check(scene._camera.global_transform.is_finite(), "Orbit invalid")
			scene._reset_camera()
			print("%s %d: %d meshes" % [category, variant + 1, meshes.size()])
			count += 1
	_check(count == 18, "Unexpected variant count")
	print("BATCH 1 CHECK: %d configurations; %d failures" % [count, failures])
	quit(1 if failures else 0)
