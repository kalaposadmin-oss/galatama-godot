class_name FishModel
extends Node3D

# Real 3D ellipsoidal body following the silhouette of the original nila concept.
# Local -Z is the mouth. Texture coordinates refer to the 1536x1024 concept image.
const XS = [50., 100., 170., 244., 318., 437., 548., 670., 795., 932., 1032., 1148., 1236., 1260.]
const TOP = [490., 445., 388., 325., 267., 215., 196., 196., 216., 261., 326., 394., 381., 390.]
const BOT = [550., 583., 627., 655., 690., 728., 734., 735., 727., 669., 609., 565., 602., 570.]
const WIDTH = [0.5, 55., 84., 111., 124., 141., 146., 135., 111., 77., 53., 35., 19., 2.]
const SpeciesFactory = preload("res://scripts/assets/fish_species_factory.gd")
var lele_mesh: MeshInstance3D
var mat: ShaderMaterial
var mesh_instance: MeshInstance3D

func profile(x: float, a: Array) -> float:
	for i in range(XS.size() - 1):
		if x <= XS[i+1]:
			return lerpf(a[i], a[i+1], clampf((x-XS[i])/(XS[i+1]-XS[i]),0,1))
	return a[-1]

func point(x: float, y: float, side: float) -> Vector3:
	return Vector3(side*0.00036,(509-y)*0.00036,(x-50)*0.00036)

func addv(st: SurfaceTool, px: float, py: float, side: float) -> void:
	st.set_uv(Vector2(px/1536.0,py/1024.0))
	st.add_vertex(point(px,py,side))

func bodyv(st: SurfaceTool, ix: int, it: int) -> void:
	var x := lerpf(50,1260,ix/50.0)
	var theta := TAU*it/32.0
	var y := lerpf(profile(x,TOP),profile(x,BOT),(1+sin(theta))*0.5)
	addv(st,x,y,profile(x,WIDTH)*cos(theta))

func fin(st: SurfaceTool, coords: Array, side: float) -> void:
	# Fan mesh with UVs kept inside the original fin silhouette.
	for i in range(1,coords.size()-1):
		for j in [0,i,i+1]:
			var p: Vector2 = coords[j]
			addv(st,p.x,p.y,side)

func _ready() -> void:
	mat = ShaderMaterial.new()
	mat.shader = preload("res://shaders/fish.gdshader")
	mat.set_shader_parameter("skin",preload("res://assets/nila.png"))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(50):
		for j in range(32):
			for pair in [[i,j],[i+1,j],[i+1,j+1],[i,j],[i+1,j+1],[i,j+1]]:
				bodyv(st,pair[0],pair[1])
	fin(st,[Vector2(1158,480),Vector2(1290,385),Vector2(1427,257),Vector2(1454,390),Vector2(1457,558),Vector2(1384,670),Vector2(1294,594),Vector2(1169,552)],0)
	fin(st,[Vector2(441,230),Vector2(455,162),Vector2(548,123),Vector2(650,112),Vector2(757,126),Vector2(882,143),Vector2(1001,170),Vector2(1113,205),Vector2(1185,251),Vector2(1193,319),Vector2(1140,371),Vector2(1024,334),Vector2(904,273),Vector2(675,205)],0)
	fin(st,[Vector2(802,708),Vector2(916,755),Vector2(1014,730),Vector2(1120,640),Vector2(1040,607),Vector2(944,659)],0)
	for side in [-1.0,1.0]:
		fin(st,[Vector2(457,560),Vector2(580,480),Vector2(735,445),Vector2(640,604),Vector2(577,660),Vector2(466,626)],side*139)
	st.generate_normals()
	mesh_instance=MeshInstance3D.new()
	mesh_instance.mesh=st.commit()
	mesh_instance.material_override=mat
	add_child(mesh_instance)

func set_species(species: String) -> void:
	if species == "Lele" and not is_instance_valid(lele_mesh):
		lele_mesh = SpeciesFactory.create("Lele")
		# Gallery mesh faces +X; simulation actor faces local -Z.
		lele_mesh.rotation.y = PI / 2.0
		lele_mesh.scale = Vector3.ONE * .40
		lele_mesh.position.z = .27
		add_child(lele_mesh)
	if is_instance_valid(lele_mesh):
		lele_mesh.visible = species == "Lele"
	mesh_instance.visible = species != "Lele"

func pose_at(p: Vector3, forward: Vector3, time: float, strength: float, size: float) -> void:
	position = p
	var d := forward.normalized()
	if d.length_squared()>0.1:
		d.y=clampf(d.y,-0.55,0.55)
		look_at_from_position(p,p+d.normalized(),Vector3.UP)
	scale=Vector3.ONE*size
	mat.set_shader_parameter("swim_time",time)
	mat.set_shader_parameter("swim_strength",strength)

	if is_instance_valid(lele_mesh) and lele_mesh.visible:
		var skin := lele_mesh.material_override as ShaderMaterial
		skin.set_shader_parameter("phase",time*TAU*1.05)
		skin.set_shader_parameter("amplitude",clampf(strength*.10,.008,.16))
