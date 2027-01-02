extends RefCounted
## Head origin at eye height, with ear canals near Z=0.
const Surface = preload("res://scripts/arena/study/surface.gd")
const CAP := Color("#35353c")
const EDGE := Color("#464955")


static func build() -> ArrayMesh:
	var g := Surface.new()
	# Height, breadth, depth and centre. More rings at the mouth and nose.
	var rows := [
		[-.119,.012,.020,.077],[-.115,.026,.034,.069],[-.109,.036,.047,.058],
		[-.101,.044,.062,.044],[-.089,.052,.073,.03],[-.082,.057,.079,.025],
		[-.076,.06,.08,.027],[-.071,.061,.083,.023],[-.066,.063,.085,.023],
		[-.058,.066,.086,.019],[-.049,.069,.088,.014],[-.043,.071,.09,.011],
		[-.038,.072,.091,.009],[-.032,.074,.092,.006],[-.025,.076,.093,.005],
		[-.015,.077,.094,.002],[0,.077,.094,0],[.01,.078,.098,0],
		[.018,.079,.099,0],[.028,.08,.1,-.001],[.042,.081,.103,-.008],
		[.06,.081,.104,-.009],[.079,.073,.09,-.014],[.10,.055,.07,-.012],
		[.119,.019,.023,-.012],[.120,.001,.001,-.012]]
	g.loft(rows,Color.WHITE,64,g.PORTRAIT,func(p:Vector3,a:float,j:int):
		var d := absf(p.x)
		if cos(a)>.0:
			var bridge := [.0,.0,.0,.0,.0,.0,.0,.0,.0,.0,.004,.014,.022,.024,.02,.016,.009,.005,.002,.0,.0,.0,.0,.0,.0,.0]
			p.z += float(bridge[j])*exp(-pow(d/.012,2.0))
			p.z += .008*exp(-pow((d-.014)/.006,2.0)-pow((p.y+.039)/.007,2.0))
			p.z -= .006*exp(-pow((d-.031)/.019,2.0)-pow(p.y/.01,2.0))
			p.z += .006*exp(-pow((d-.044)/.018,2.0)-pow((p.y+.02)/.021,2.0))
		# Narrow brim shadow, hairline, underside of chin.
		var shade := .98-.28*smoothstep(.0,.042,p.y)-.18*(1.-smoothstep(-.12,-.10,p.y))
		return [p,Color(1,shade,1)])
	for s in [-1.0,1.0]:
		# Curved pinna uses the side portrait's actual ear, not a skin-coloured ball.
		g.loft([[-.058,.003,.005,-.001],[-.053,.008,.011,0],[-.041,.011,.014,-.002],
			[-.025,.013,.016,-.005],[-.009,.012,.013,-.008],[-.001,.006,.008,-.01],
			[.001,.002,.003,-.01]],Color.WHITE,18,g.PORTRAIT,func(p:Vector3,_a:float,_j:int):
				p.x += s*.074
				return [p,Color.WHITE])
	# Full occipital hair volume capped by a six-panel twill crown.
	g.loft([[-.071,.042,.027,-.039],[-.056,.063,.042,-.04],[-.032,.072,.052,-.042],
		[.002,.08,.079,-.028],[.03,.083,.094,-.016],[.058,.081,.094,-.018]],
		Color("#211f24"),32,g.FABRIC)
	var cap_start := g.vertices.size()
	var crown := [[.027,.084,.106,-.003],[.03,.087,.109,-.003],[.037,.087,.109,-.003],
		[.065,.086,.108,-.004],[.087,.083,.103,-.006],[.105,.076,.094,-.008],
		[.121,.061,.075,-.009],[.132,.041,.048,-.01],[.138,.018,.022,-.01],[.139,.001,.001,-.01]]
	g.loft(crown,CAP,48,g.FABRIC)
	for j in 6:
		var seam := []
		var a := j*PI/3.
		for r in crown:
			seam.append(Vector3(sin(a)*(r[1]+.0004),r[0],cos(a)*(r[2]+.0004)+r[3]))
		g.pipe(seam,.00065,EDGE,g.FABRIC,5)
	g.oval(Vector3(0,.14,-.01),Vector3(.008,.004,.008),CAP)
	# Arched visor including its underside, bound edge and concentric stitching.
	for i in 2:
		var offset := g.vertices.size()
		for j in 10:
			var stripe := []
			for k in 33:
				var x := (k-16)/16.0
				var p := Vector3(x*.084,.039-.012*x*x-.011*j/9.0-.003*i,
					lerpf(.098-.074*pow(absf(x),3.5),.171-.126*pow(absf(x),3.2),j/9.0))
				stripe.append(p+Vector3.UP*.0003)
				g.vertex(p, Vector3(.54*x,1,.19)*(1-2*i),CAP if i==0 else Color("#141722"),g.FABRIC,Vector2(k/32.,j/9.))
				if j and k:
					var idx := offset+j*33+k
					g.quad(idx-34,idx-33,idx,idx-1)
			if j and i:
				g.quad(offset+(j-1)*33,offset+j*33,offset+(j-10)*33,offset+(j-11)*33)
				g.quad(offset+j*33-1,offset+j*33+32,offset+(j-10)*33+32,offset+(j-10)*33-1)
			if not i and j>=7:
				g.pipe(stripe,.0019 if j==9 else .00038, EDGE,g.FABRIC,6)
	# Tilt the cap back from the eyes, rotating all seams with the brim.
	var tilt := Basis(Vector3.RIGHT,-.134)
	for i in range(cap_start,g.vertices.size()):
		g.vertices[i] = tilt*g.vertices[i]
		g.normals[i] = tilt*g.normals[i]
	return g.mesh()
