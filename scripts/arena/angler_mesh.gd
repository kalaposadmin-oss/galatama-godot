extends RefCounted
## Cross sections [height, half-width, front depth, rear depth, forward offset].
## Local +Z faces the pond. Shared across every seat.
static func build(head: bool) -> ArrayMesh:
	var rows := [
		[-.125,.021,.028,.025,.057],[-.114,.046,.045,.053,.042],
		[-.087,.067,.069,.079,.021],[-.052,.078,.088,.096,.007],
		[-.025,.080,.098,.104,.002],[.015,.081,.091,.111,0],
		[.048,.080,.093,.109,0],[.085,.073,.082,.091,0],
		[.111,.048,.061,.057,0],[.126,.001,.001,.001,0]
	] if head else [
		[-.32,.17,.142,.139,0],[-.266,.18,.13,.129,0],
		[-.245,.172,.128,.125,0],[-.18,.178,.148,.118,0],
		[-.135,.17,.145,.12,0],[-.065,.164,.134,.128,0],
		[.035,.187,.137,.137,.004],[.13,.212,.138,.128,.012],
		[.19,.214,.117,.115,.012],[.22,.161,.107,.099,.015],
		[.244,.093,.086,.082,.015],[.25,.072,.070,.075,.015]]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 24 if head else 16
	for j in range(rows.size()-1):
		for k in range(n):
			for pair in [Vector2i(0,0),Vector2i(0,1),Vector2i(1,1),Vector2i(0,0),Vector2i(1,1),Vector2i(1,0)]:
				var row: Array = rows[j+pair.y]
				var u := float(k+pair.x)/n
				var angle := TAU*u
				var z := cos(angle)
				var x := sin(angle)
				var p := Vector3(x*row[1],row[0],row[4]+z*(row[2] if z>0 else row[3]))
				if head and j+pair.y == 4:
					p.z += .018*pow(maxf(z,0),42)
				var uv := Vector2(.02+.46*u,.52+.46*(.25-p.y)/.55)
				if head:
					var front := cos(TAU*(k+.5)/n) > .69
					var tx := .25-p.x*2.08 if front else .75+p.z*1.92
					uv = Vector2(clampf(tx,.035,.974),clampf(.246-p.y*1.87,.016,.48))
				st.set_uv(uv)
				st.add_vertex(p)
	st.generate_normals()
	st.index()
	return st.commit()
