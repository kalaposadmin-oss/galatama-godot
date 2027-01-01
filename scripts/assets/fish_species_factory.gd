extends RefCounted
## Pixel landmarks on the side plates. Each body section records x, crown, belly,
## half-width. +X points towards the mouth. The two sides share a texture.
const SPECIES := ["Nila", "Lele", "Bawal"]
const SKIN = preload("res://shaders/species_preview.gdshader")
const PLATES := {
	"Nila": "res://assets/nila.png",
	"Lele": "res://assets/lele.webp",
	"Bawal": "res://assets/bawal.webp",
}
const PLATE_SIZES := {"Nila": Vector2(1536,1024), "Lele": Vector2(2172,724), "Bawal": Vector2(1536,1024)}
const PROFILES := {
	"Nila": [
		[53,486,550,3],[72,464,563,34],[112,437,587,63],[160,395,611,87],
		[224,352,642,105],[315,274,683,128],[414,228,716,145],[540,202,728,155],
		[670,197,731,151],[795,220,726,135],[918,262,683,108],[1025,332,620,76],
		[1090,386,570,54],[1152,400,563,45],[1210,390,582,31],[1240,403,575,4]],
	"Lele": [
		[220,333,350,8],[250,310,378,65],[300,285,404,114],[445,244,434,161],
		[580,211,458,168],[720,203,469,151],[900,211,465,139],[1100,222,450,121],
		[1350,237,432,98],[1600,252,407,73],[1800,270,381,54],[1870,275,384,35],[1930,260,399,3]],
	"Bawal": [
		[34,551,620,4],[59,515,654,47],[120,466,696,92],[205,390,737,130],
		[315,307,801,155],[448,250,850,173],[575,218,855,181],[680,220,846,174],
		[800,255,829,150],[900,319,815,125],[1000,363,747,96],[1085,398,657,73],
		[1140,427,584,52],[1187,437,580,42],[1228,423,595,27],[1270,411,580,4]],
}
const ANCHORS := {"Nila":[770,490,1450], "Lele":[1110,333,2120], "Bawal":[766,520,1490]
}
const STEPS := [Vector2i(0,0),Vector2i(1,0),Vector2i(1,1),Vector2i(0,0),Vector2i(1,1),Vector2i(0,1)]
var st := SurfaceTool.new()
var plate_size: Vector2
var profile: Array
var origin: Vector2
var unit: float
static var mesh_cache: Dictionary = {}

static func create(species: String) -> MeshInstance3D:
	return new()._build(species)

func _build(species: String) -> MeshInstance3D:
	plate_size = PLATE_SIZES[species]
	profile = PROFILES[species]
	var a: Array = ANCHORS[species]
	origin = Vector2(a[0],a[1])
	unit = 1.62 / float(a[2])
	var result := MeshInstance3D.new()
	result.name = species + "Mesh"
	if not mesh_cache.has(species):
		var baked_path := "res://assets/gallery_meshes/%s.res" % species.to_lower()
		if ResourceLoader.exists(baked_path):
			mesh_cache[species] = load(baked_path) as ArrayMesh
		else:
			mesh_cache[species] = _generate_mesh(species)
	result.mesh = mesh_cache[species]
	var material := ShaderMaterial.new()
	material.shader = SKIN
	material.set_shader_parameter("skin",load(PLATES[species]) as Texture2D)
	material.set_shader_parameter("snout", (origin.x-profile[0][0])*unit)
	result.material_override = material
	result.extra_cull_margin = 0.36
	return result

func _generate_mesh(species: String) -> ArrayMesh:
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_body()
	match species:
		"Nila": _nila()
		"Lele": _lele()
		"Bawal": _bawal()
	st.generate_normals()
	st.index()
	return st.commit()

func _vertex(p: Vector2, z: float, flex := 0.0, tint := Color.WHITE) -> void:
	st.set_color(tint)
	st.set_uv(p / plate_size)
	st.set_uv2(Vector2(flex,0))
	st.add_vertex(Vector3(origin.x-p.x,origin.y-p.y,z)*unit)

func _section(x: float) -> Vector3:
	for i in range(1,profile.size()):
		var a: Array = profile[i-1]
		var b: Array = profile[i]
		if x <= b[0]:
			var t: float = clampf((x-a[0])/float(b[0]-a[0]),0,1)
			return Vector3(a[1],a[2],a[3]).lerp(Vector3(b[1],b[2],b[3]),t)
	var last: Array = profile[-1]
	return Vector3(last[1],last[2],last[3])

func _depth(p: Vector2) -> float:
	var s := _section(p.x)
	var h := (p.y-s.x)/(s.y-s.x)*2.0-1.0
	return s.z*sqrt(maxf(0,1-h*h))

func _body() -> void:
	const SEGMENTS := 40
	var rings := []
	for i in range(profile.size()-1):
		for k in range(4):
			rings.append(lerpf(profile[i][0],profile[i+1][0],k/4.0))
	rings.append(float(profile[-1][0]))
	for i in range(rings.size()-1):
		for j in range(SEGMENTS):
			for step in STEPS:
				var x: float = rings[i+step.x]
				var s := _section(x)
				var angle: float = TAU*((j+step.y)%SEGMENTS)/SEGMENTS
				_vertex(Vector2(x,lerpf(s.x,s.y,0.5-0.5*sin(angle))),cos(angle)*s.z)
	for end in [0,-1]:
		var x: float = rings[end]
		var s := _section(x)
		for j in range(SEGMENTS):
			_vertex(Vector2(x,(s.x+s.y)*0.5),0)
			for k in ([0,1] if end == 0 else [1,0]):
				var angle: float = TAU*((j+k)%SEGMENTS)/SEGMENTS
				_vertex(Vector2(x,lerpf(s.x,s.y,0.5-0.5*sin(angle))),cos(angle)*s.z)

## Paired root/edge landmarks form flexible membranes. Paired fins conform to
## the flank at the root then lift away from the skin towards the tip.
func _fin(rows: Array, lift := 0.0) -> void:
	for side in ([-1.0,1.0] if lift > 0 else [0.0]):
		for i in range(rows.size()-1):
			for j in range(7):
				for step in STEPS:
					var row: Array = rows[i+step.x]
					var t: float = (j+step.y)/7.0
					var p := Vector2(row[0],row[1]).lerp(Vector2(row[2],row[3]),t)
					var z: float = side*(_depth(p)+1.5+lift*t*t)
					_vertex(p,z,t)

func _nila() -> void:
	_fin([[412,235,420,206],[450,225,452,169],[477,216,491,139],[516,209,540,116],
		[555,202,589,108],[600,199,640,104],[655,197,690,105],[712,207,739,107],
		[788,224,833,122],[865,252,929,147],[943,295,1039,169],[1000,331,1127,198],
		[1038,360,1184,238],[1060,374,1205,273],[1078,393,1184,327],[1086,398,1154,364],[1090,400,1101,374]])
	_fin([[1160,406,1205,381],[1180,415,1320,294],[1195,439,1410,246],[1200,450,1457,250],
		[1200,465,1480,300],[1200,490,1490,402],[1200,513,1477,515],[1200,542,1486,622],
		[1190,555,1457,695],[1180,560,1410,703],[1164,556,1310,648],[1150,555,1205,589]])
	_fin([[811,716,856,760],[870,692,941,780],[950,650,1050,782],[1015,615,1145,772],
		[1040,594,1205,753],[1055,576,1165,650],[1070,572,1132,595],[1085,569,1095,585]])
	_fin([[455,552,529,503],[457,569,646,451],[461,584,735,442],[466,603,681,545],
		[473,617,629,632],[481,628,566,655],[490,635,520,645]],48)
	_fin([[464,711,512,751],[495,718,665,873],[542,720,654,815],[580,725,630,755]],38)

func _lele() -> void:
	_fin([[750,220,790,188],[865,229,880,153],[950,235,970,146],[1170,247,1180,154],
		[1460,260,1460,167],[1640,275,1660,184],[1780,286,1810,207],[1830,290,1880,226],[1860,290,1910,248]])
	_fin([[1080,430,1120,478],[1170,426,1220,501],[1330,410,1370,510],[1510,390,1550,501],
		[1690,372,1710,475],[1790,367,1820,443],[1850,364,1880,407]])
	_fin([[1830,288,1930,250],[1870,297,2010,218],[1890,308,2080,212],[1900,318,2130,237],
		[1900,335,2155,284],[1900,352,2159,360],[1890,365,2136,420],[1880,370,2092,456],
		[1850,374,2010,454],[1830,370,1910,408]])
	_fin([[580,390,707,364],[585,397,753,373],[590,403,778,403],[600,412,782,460],
		[605,420,760,500],[614,425,715,503],[622,430,660,475]],78)
	_fin([[922,451,1000,456],[933,453,1055,486],[941,457,1034,528],[955,461,985,500]],46)
	for side in [-1,1]:
		for j in range(4):
			var start := Vector3(255+j*14,323+j*19,side*(46+j*9))
			var tip := Vector3([32,15,115,260][j],[181,440,603,568][j],side*[250,310,182,116][j])
			var control := Vector3([105,-28,70,214][j],[268,365,473,522][j],side*270)
			_barbel(start,control,tip)

func _barbel(a: Vector3,b: Vector3,c: Vector3) -> void:
	for i in range(20):
		for j in range(6):
			for step in STEPS:
				var t: float = (i+step.x)/20.0
				var p := a.lerp(b,t).lerp(b.lerp(c,t),t)
				var tangent := (b-a).lerp(c-b,t).normalized()
				var u := tangent.cross(Vector3.BACK).normalized()
				var v := tangent.cross(u)
				var theta: float = (j+step.y)*TAU/6
				p += (u*cos(theta)+v*sin(theta))*lerpf(6.0,0.8,t)
				_vertex(Vector2(p.x,p.y),p.z,0.3*t,Color(0.28,0.22,0.16,0))

func _bawal() -> void:
	_fin([[600,245,628,197],[668,245,725,104],[723,260,807,51],[782,277,872,29],
		[833,307,903,66],[884,331,955,174],[913,352,1000,243],[927,358,1022,311],[933,360,966,328]])
	_fin([[1051,398,1078,370],[1090,426,1113,356],[1118,436,1144,364],[1130,445,1161,400],[1140,446,1145,417]])
	_fin([[1165,455,1250,403],[1200,464,1370,303],[1220,477,1450,258],[1235,490,1510,251],
		[1240,498,1475,350],[1240,505,1410,479],[1240,515,1402,514],[1240,526,1437,605],
		[1240,542,1494,728],[1230,554,1515,822],[1210,565,1435,798],[1190,570,1360,745],[1185,565,1240,620]])
	_fin([[857,801,915,853],[916,779,1003,933],[954,758,1101,979],[1000,716,1113,873],
		[1040,669,1152,768],[1090,607,1174,680],[1117,582,1162,592]])
	_fin([[309,696,425,664],[318,705,513,653],[326,714,573,665],[337,724,502,723],
		[351,733,435,752],[358,740,394,748]],61)
	_fin([[585,837,657,841],[607,840,726,855],[620,845,740,910],[632,847,732,995],[644,846,685,948]],47)
