extends RefCounted
## One indexed mesh per articulated piece. All dimensions are metres; +Z is forward.
## The two UV sets address front/profile for skin or grain coordinates for fabric.
var vertices := PackedVector3Array()
var normals := PackedVector3Array()
var colors := PackedColorArray()
var uv := PackedVector2Array()
var uv2 := PackedVector2Array()
var indices := PackedInt32Array()

const PLAIN := 0.0
const FABRIC := 0.3
const METAL := 0.6
const PORTRAIT := 1.0

func vertex(p: Vector3, normal: Vector3, tint: Color, mode: float, tex := Vector2.ZERO, side := Vector2.ZERO) -> void:
	vertices.append(p)
	normals.append(normal.normalized())
	colors.append(Color(tint, mode))
	uv.append(tex)
	uv2.append(side)

func quad(a: int, b: int, c: int, d: int) -> void:
	indices.append_array(PackedInt32Array([a,b,c,a,c,d]))

func mesh() -> ArrayMesh:
	var data := []
	data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX] = vertices
	data[Mesh.ARRAY_NORMAL] = normals
	data[Mesh.ARRAY_COLOR] = colors
	data[Mesh.ARRAY_TEX_UV] = uv
	data[Mesh.ARRAY_TEX_UV2] = uv2
	data[Mesh.ARRAY_INDEX] = indices
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, data)
	return out

## Circular loft around local Y. Rows = height, X radius, Z radius, Z offset, X offset.
## Optional sculpt callback returns deformed position and tint. Smooth shared seams.
func loft(rows: Array, tint: Color, n := 20, mode := PLAIN, sculpt := Callable(),
		frame := Transform3D.IDENTITY) -> void:
	var start := vertices.size()
	var stride := n+1
	for j in rows.size():
		var r: Array = rows[j]
		for k in stride:
			var a := TAU * float(k%n)/n
			var p := Vector3(r[1]*sin(a), r[0], r[2]*cos(a))
			if r.size()>3: p.z += r[3]
			if r.size()>4: p.x += r[4]
			var col := tint
			if sculpt.is_valid():
				var shape: Array = sculpt.call(p,a,j)
				p = shape[0]
				col = shape[1]
			var tex := Vector2(float(k)/n, float(j)/(rows.size()-1))
			var profile := Vector2.ZERO
			if mode == PORTRAIT:
				# Orthographic calibration of the paired portraits in arena_atlas.
				var h := clampf(267.0-p.y*2920.0,6,614)
				tex = Vector2(clampf(313.0-p.x*2920.0,96,530),h)/1254.0
				profile = Vector2(clampf(886.0+p.z*2840.0,650,1105),h)/1254.0
				# Baked projection blend remains stable when the camera or head turns.
				col = Color(smoothstep(.047,.074,absf(p.x)) if p.z>.02 else 1.0,col.g,col.b)
			vertex(frame*p, Vector3.UP, col, mode, tex, profile)
			if j and k:
				var i := vertices.size()-1
				quad(i-stride-1,i-1,i,i-stride)
	for j in rows.size():
		for k in stride:
			var i := start + j*stride
			var dx := vertices[i+(k+1)%n]-vertices[i+(k+n-1)%n]
			var dy := vertices[i+k+(stride if j+1<rows.size() else 0)]-vertices[i+k-(stride if j else 0)]
			normals[i+k] = dx.cross(dy).normalized()

func oval(center: Vector3, radii: Vector3, tint: Color, mode := PLAIN, n := 12,
		rot := Basis.IDENTITY) -> void:
	var rings := maxi(n/2,5)
	var rows := []
	for j in rings+1:
		var t := PI*(float(j)/rings-.5)
		var s := maxf(cos(t),.001)
		rows.append([radii.y*sin(t),radii.x*s,radii.z*s])
	loft(rows,tint,n,mode,Callable(),Transform3D(rot,center))

## Parallel-transported rings avoid twists in curved fingers, trim and metal tubing.
func pipe(path: Array, radius: float, color: Color, mode := PLAIN, n := 8, widths := []) -> void:
	var axis := Vector3.UP
	for j in path.size():
		var tangent: Vector3 = (path[mini(j+1,path.size()-1)]-path[maxi(j-1,0)]).normalized()
		if absf(axis.dot(tangent))>.97:
			axis = Vector3.RIGHT if absf(tangent.x)<.9 else Vector3.BACK
		axis = axis.slide(tangent).normalized()
		var other := tangent.cross(axis)
		var r: float = radius if widths.is_empty() else widths[j]
		for k in n:
			var a := TAU*k/n
			var normal := axis*cos(a) + other*sin(a)
			vertex(path[j]+normal*r, normal,color,mode,Vector2(float(k)/n,float(j)/(path.size()-1)))
			if j:
				var i := vertices.size()-1
				var b := i+1 if k+1<n else i+1-n
				quad(i-n,i,b,b-n)
		if j==0 or j==path.size()-1:
			var base := vertices.size()-n
			for k in range(1,n-1):
				indices.append_array(PackedInt32Array([base,base+k,base+k+1]))
