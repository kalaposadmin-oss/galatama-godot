extends RefCounted
## Isolated visual asset data, not real fish weight or fishing simulation data.
## Local +X = head; +Y = dorsal; tail motion is in Z.
const SPECIES := ["Nila", "Lele", "Bawal"]
const SKIN = preload("res://shaders/species_preview.gdshader")
# Ordered x, vertical radius, side radius, centre-y, from tail wrist to snout.
const PROFILES := {
	"Nila": [
		Vector4(-0.61,0.035,0.035,0.0), Vector4(-0.47,0.096,0.065,0.0),
		Vector4(-0.25,0.205,0.109,0.015), Vector4(0.00,0.255,0.137,0.015),
		Vector4(0.24,0.219,0.124,0.0), Vector4(0.39,0.145,0.105,-0.016),
		Vector4(0.51,0.08,0.071,-0.035), Vector4(0.57,0.021,0.023,-0.04)],
	"Lele": [
		Vector4(-0.67,0.036,0.029,0.0), Vector4(-0.52,0.064,0.052,0.0),
		Vector4(-0.29,0.098,0.088,0.0), Vector4(-0.06,0.119,0.112,0.0),
		Vector4(0.21,0.126,0.144,0.0), Vector4(0.44,0.108,0.167,-0.014),
		Vector4(0.58,0.064,0.141,-0.027), Vector4(0.63,0.018,0.030,-0.029)],
	"Bawal": [
		Vector4(-0.51,0.035,0.034,0.0), Vector4(-0.41,0.125,0.062,0.0),
		Vector4(-0.24,0.281,0.105,0.011), Vector4(-0.02,0.336,0.145,0.018),
		Vector4(0.19,0.285,0.141,0.004), Vector4(0.36,0.178,0.105,-0.014),
		Vector4(0.48,0.070,0.059,-0.034), Vector4(0.52,0.022,0.018,-0.037)],
}
const PALETTES := {
	"Nila": [Color("#58664d"),Color("#9ca68b"),Color("#d5c8a7"),Color("#66735a"),Color("#3c4b3c")],
	"Lele": [Color("#333b39"),Color("#545f56"),Color("#a9a395"),Color("#626459"),Color("#394039")],
	"Bawal": [Color("#485557"),Color("#aab5ad"),Color("#ba7450"),Color("#665d50"),Color("#3b4a4b")],
}

static func create(species: String) -> MeshInstance3D:
	assert(SPECIES.has(species))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_body(st, species)
	_fins(st, species)
	_face(st, species)
	st.generate_normals()
	st.index()
	var result := MeshInstance3D.new()
	result.name = species + "Mesh"
	result.mesh = st.commit()
	var material := ShaderMaterial.new()
	material.shader = SKIN
	material.set_shader_parameter("scale_pattern", 0.0 if species == "Lele" else 1.0)
	result.material_override = material
	# Allow for shader-driven tail excursion and barbel motion.
	result.extra_cull_margin = 0.32
	return result

static func _profile(species: String, x: float) -> Vector4:
	var rows: Array = PROFILES[species]
	for i in range(rows.size() - 1):
		var a: Vector4 = rows[i]
		var b: Vector4 = rows[i + 1]
		if x <= b.x:
			var t := clampf((x-a.x)/(b.x-a.x), 0.0, 1.0)
			# Smooth cubic interpolation with local tangents for continuous contours.
			var pre: Vector4 = rows[maxi(0,i-1)]
			var post: Vector4 = rows[mini(rows.size()-1,i+2)]
			var m0 := (b-pre)*(b.x-a.x)/maxf(0.001,b.x-pre.x)
			var m1 := (post-a)*(b.x-a.x)/maxf(0.001,post.x-a.x)
			var p := a.cubic_interpolate(b, a-m0, b+m1, t)
			return Vector4(x,maxf(0.002,p.y),maxf(0.002,p.z),p.w)
	return rows[-1]

static func _v(st: SurfaceTool, p: Vector3, c: Color, uv: Vector2 = Vector2(0,-1)) -> void:
	st.set_color(c)
	st.set_uv(uv)
	st.add_vertex(p)

static func _body_vertex(st: SurfaceTool, species: String, x: float, angle: float, u: float, v: float) -> void:
	var p := _profile(species,x)
	var y := sin(angle)
	var side := cos(angle)
	var palette: Array = PALETTES[species]
	var color: Color = palette[1]
	if y > 0.0:
		color = color.lerp(palette[0],pow(y,1.4)*0.90)
	else:
		color = color.lerp(palette[2],pow(-y,2.4)*0.90)
	if species == "Nila":
		var bands := pow(0.5+0.5*cos(x*44.0+y*1.65),4.0)
		color = color.darkened(bands*0.23*(1.0-absf(y))*(1.0-smoothstep(0.16,0.46,x)))
	elif species == "Lele":
		color = color.darkened(0.055*(0.5+0.5*sin(x*63.0+sin(angle*22.0)*3.0)))
	else:
		color = color.darkened(0.08*(0.5+0.5*cos(x*19.0)))
	_v(st,Vector3(x,p.w+p.y*y,p.z*side),color,Vector2(u,v))

static func _body(st: SurfaceTool,species: String) -> void:
	var rows: Array = PROFILES[species]
	var lo: float = rows[0].x
	var hi: float = rows[-1].x
	const RINGS = 44
	const SEGMENTS = 32
	for i in range(RINGS):
		for j in range(SEGMENTS):
			for pair in [Vector2i(i,j),Vector2i(i+1,j+1),Vector2i(i+1,j), Vector2i(i,j),Vector2i(i,j+1),Vector2i(i+1,j+1)]:
				var u: float = float(pair.x)/RINGS
				var v: float = float(pair.y)/SEGMENTS
				_body_vertex(st,species,lerpf(lo,hi,u),v*TAU,u,v)
	# Fully capped snout/tail wrist (hidden beneath mouth and tail fin).
	for x in [lo,hi]:
		var p := _profile(species,x)
		for j in range(SEGMENTS):
			var a := float(j)/SEGMENTS*TAU
			var b := float(j+1)/SEGMENTS*TAU
			var center := Vector3(x,p.w,0)
			var pa := center+Vector3(0,sin(a)*p.y,cos(a)*p.z)
			var pb := center+Vector3(0,sin(b)*p.y,cos(b)*p.z)
			var c: Color = PALETTES[species][1]
			_v(st,center,c); _v(st,pa if x == lo else pb,c); _v(st,pb if x == lo else pa,c)

# Fin strip: paired root/tip samples, built as a one-piece web with fine radial rays.
static func _fin(st: SurfaceTool, roots: Array, tips: Array, base: Color, edge: Color) -> void:
	const RAY_SUB = 5
	const DEPTH = 4
	for i in range((roots.size()-1)*RAY_SUB):
		for j in range(DEPTH):
			for q in [Vector2i(i,j),Vector2i(i+1,j),Vector2i(i+1,j+1),Vector2i(i,j),Vector2i(i+1,j+1),Vector2i(i,j+1)]:
				var index: int = mini(roots.size()-2,int(q.x/RAY_SUB))
				var t: float = float(q.x)/RAY_SUB-index
				var f: float = float(q.y)/DEPTH
				var root: Vector3 = roots[index].lerp(roots[index+1],t)
				var tip: Vector3 = tips[index].lerp(tips[index+1],t)
				var point := root.lerp(tip,f)
				# Very slight web pleat, never a floating disconnected ray.
				point.z += sin(t*TAU)*sin(f*PI)*0.003
				var c := base.lerp(edge,pow(f,0.9)).darkened(0.17 if q.x%RAY_SUB == 0 else 0.0)
				_v(st,point,c,Vector2(-f,-1))

static func _median_fin(st: SurfaceTool,species: String,xs: Array,ys: Array,upper: bool,base: Color,edge: Color) -> void:
	var roots: Array = []
	var tips: Array = []
	for i in range(xs.size()):
		var x: float = xs[i]
		var p := _profile(species,x)
		roots.append(Vector3(x,p.w+p.y*(0.78 if upper else -0.78),0))
		tips.append(Vector3(x,ys[i],0))
	_fin(st,roots,tips,base,edge)

static func _fins(st: SurfaceTool,species: String) -> void:
	var palette: Array = PALETTES[species]
	var base: Color = palette[3]
	var edge: Color = palette[4]
	var tail_x: float = PROFILES[species][0].x
	var roots: Array = []
	var tips: Array = []
	var tail_shape: Array
	match species:
		"Nila":
			_median_fin(st,species,[0.20,0.10,-0.03,-0.16,-0.29,-0.43,-0.50], [0.20,0.33,0.36,0.32,0.29,0.23,0.10],true,base,edge)
			_median_fin(st,species,[-0.06,-0.18,-0.31,-0.45],[-0.22,-0.32,-0.29,-0.11],false,base,edge)
			tail_shape = [Vector2(-0.89,0.20),Vector2(-0.97,0.13),Vector2(-0.99,0),Vector2(-0.97,-0.13),Vector2(-0.89,-0.20)]
		"Lele":
			_median_fin(st,species,[0.25,0.10,-0.08,-0.25,-0.42,-0.58,-0.65],[0.14,0.21,0.20,0.17,0.12,0.075,0.043],true,base,edge)
			_median_fin(st,species,[-0.05,-0.19,-0.36,-0.52,-0.64],[-0.11,-0.16,-0.13,-0.10,-0.04],false,base,edge)
			tail_shape = [Vector2(-0.85,0.11),Vector2(-0.93,0.087),Vector2(-0.96,0),Vector2(-0.93,-0.087),Vector2(-0.85,-0.11)]
		_:
			_median_fin(st,species,[0.10,0.01,-0.10,-0.22,-0.31],[0.29,0.49,0.42,0.32,0.21],true,base,edge)
			_median_fin(st,species,[-0.04,-0.15,-0.30,-0.41],[-0.32,-0.43,-0.32,-0.13],false,base,edge)
			_median_fin(st,species,[-0.31,-0.36,-0.40],[0.20,0.24,0.15],true,base,edge)
			tail_shape = [Vector2(-0.86,0.215),Vector2(-0.93,0.18),Vector2(-0.71,0),Vector2(-0.93,-0.18),Vector2(-0.86,-0.215)]
	for i in range(tail_shape.size()):
		var tip: Vector2 = tail_shape[i]
		roots.append(Vector3(tail_x+0.018,lerpf(0.035,-0.035,float(i)/(tail_shape.size()-1)),0))
		tips.append(Vector3(tip.x,tip.y,0))
	_fin(st,roots,tips,base,edge)
	for side in [-1.0,1.0]:
		var root_z: float = _profile(species,0.18).z*0.88*side
		_fin(st,[Vector3(0.23,-0.055,root_z),Vector3(0.18,-0.09,root_z),Vector3(0.12,-0.10,root_z*0.9)],
			[Vector3(-0.02,-0.07,root_z+side*0.15),Vector3(-0.16,-0.14,root_z+side*0.11),Vector3(-0.08,-0.21,root_z+side*0.065)],base,edge)
		var belly: float = -_profile(species,0.035).y*0.70
		_fin(st,[Vector3(0.055,belly,side*0.052),Vector3(-0.02,belly,side*0.046),Vector3(-0.10,belly*0.92,side*0.037)],
			[Vector3(-0.11,belly-0.10,side*0.10),Vector3(-0.22,belly-0.075,side*0.085),Vector3(-0.18,belly-0.01,side*0.06)],base,edge)

static func _tube(st: SurfaceTool,points: Array,radius: float,end_radius: float,color: Color) -> void:
	const SIDES = 7
	for i in range(points.size()-1):
		var a: Vector3 = points[i]
		var b: Vector3 = points[i+1]
		var axis := (b-a).normalized()
		var hint := Vector3.UP if absf(axis.dot(Vector3.UP)) < 0.9 else Vector3.FORWARD
		var u := axis.cross(hint).normalized()
		var v := axis.cross(u).normalized()
		var ra := lerpf(radius,end_radius,float(i)/(points.size()-1))
		var rb := lerpf(radius,end_radius,float(i+1)/(points.size()-1))
		for j in range(SIDES):
			var n := u*cos(TAU*j/SIDES)+v*sin(TAU*j/SIDES)
			var m := u*cos(TAU*(j+1)/SIDES)+v*sin(TAU*(j+1)/SIDES)
			for point in [a+n*ra,b+n*rb,b+m*rb,a+n*ra,b+m*rb,a+m*ra]:
				_v(st,point,color)

static func _eye(st: SurfaceTool,center: Vector3,radii: Vector3,color: Color) -> void:
	for i in range(12):
		for j in range(20):
			for q in [Vector2i(i,j),Vector2i(i+1,j),Vector2i(i+1,j+1),Vector2i(i,j),Vector2i(i+1,j+1),Vector2i(i,j+1)]:
				var theta := float(q.x)/12.0*PI
				var phi := float(q.y)/20.0*TAU
				var direction := Vector3(sin(theta)*cos(phi),cos(theta),sin(theta)*sin(phi))
				_v(st,center+direction*radii,color)

static func _face(st: SurfaceTool,species: String) -> void:
	var eye_x := 0.37 if species == "Nila" else (0.44 if species == "Lele" else 0.31)
	var eye_y := 0.065 if species == "Lele" else 0.092
	var eye_r := 0.024 if species == "Lele" else 0.038
	var p := _profile(species,eye_x)
	for side in [-1.0,1.0]:
		var eye_z: float = p.z*sqrt(maxf(0.1,1.0-pow((eye_y-p.w)/p.y,2.0)))*side
		_eye(st,Vector3(eye_x,eye_y,eye_z),Vector3(eye_r*1.18,eye_r*1.18,eye_r*0.45),Color("#343a32"))
		_eye(st,Vector3(eye_x,eye_y,eye_z+side*eye_r*0.29),Vector3(eye_r*0.90,eye_r*0.90,eye_r*0.36),Color("#b88c50") if species != "Lele" else Color("#827c66"))
		_eye(st,Vector3(eye_x+eye_r*0.12,eye_y,eye_z+side*eye_r*0.52),Vector3(eye_r*0.54,eye_r*0.57,eye_r*0.27),Color("#111715"))
		_eye(st,Vector3(eye_x+eye_r*0.21,eye_y+eye_r*0.28,eye_z+side*eye_r*0.74),Vector3(eye_r*0.13,eye_r*0.13,eye_r*0.075),Color("#e9e9d3"))
		var gill: Array = []
		for i in range(13):
			var theta := lerpf(-1.04,1.05,i/12.0)
			var x: float = eye_x-0.125-0.042*cos(theta)
			var gp := _profile(species,x)
			gill.append(Vector3(x,gp.w+gp.y*sin(theta),side*(gp.z*cos(theta)+0.002)))
		_tube(st,gill,0.005,0.002,PALETTES[species][0].darkened(0.24))
		if species == "Lele":
			# Four pairs of tapering barbels emerge at mouth/head.
			for j in range(4):
				var start := Vector3(0.55-0.04*j,-0.035-0.012*j,side*(0.075+0.009*j))
				var path: Array = []
				for i in range(12):
					var t := i/11.0
					path.append(start+Vector3((0.14-0.05*j)*t-0.20*t*t,-0.045*t*t,side*(0.20+0.028*j)*sin(t*PI*0.58)))
				_tube(st,path,0.006-j*0.0006,0.0007,Color("#a6a08b"))
	var hi: float = PROFILES[species][-1].x
	var mouth: Array = []
	for i in range(13):
		var z := lerpf(-0.058,0.058,i/12.0)
		var x := hi-0.009-absf(z)*0.74
		var mp := _profile(species,x)
		mouth.append(Vector3(x,mp.w-0.006,z))
	_tube(st,mouth,0.006 if species != "Lele" else 0.008,0.004,Color("#3a3430"))
