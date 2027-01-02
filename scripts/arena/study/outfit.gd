extends RefCounted
## Baked-in folds and trim, separate meshes only where the body articulates.
const Surface = preload("res://scripts/arena/study/surface.gd")
const NAVY := Color("#233354")
const INK := Color("#172039")
const TEAL := Color("#19606b")
const GOLD := Color("#d4a449")
const PANTS := Color("#46434a")
const SHOE := Color("#34343b")
const SEAM := Color("#676576")
const SKIN := Color("#99664f")

static func jersey() -> ArrayMesh:
	var g := Surface.new()
	var rows := [
		[-.033,.159,.134],[.011,.176,.142],[.03,.175,.14],[.038,.18,.145],
		[.052,.181,.144],[.058,.172,.138],[.075,.171,.137],[.102,.177,.142],
		[.117,.168,.136],[.134,.168,.131],[.18,.171,.13],[.24,.188,.137],
		[.296,.202,.141],[.349,.214,.138],[.381,.224,.131],[.409,.216,.119],
		[.437,.188,.105],[.455,.141,.091],[.464,.091,.078],[.46,.069,.065]]
	g.loft(rows,NAVY,48,g.FABRIC,func(p:Vector3,a:float,j:int):
		var side := absf(sin(a))
		p.y += .013*sin(3*a+j*.5)*sin(PI*j/(rows.size()-1))
		var col := TEAL if side>.89 else NAVY
		if j==2 or j==5 or j==8: col *= Color(.78,.79,.82)
		return [p,col])
	# Lateral seam follows the shoulder down to the waistband.
	for s in [-1.,1.]:
		var edge := []
		for j in range(3,19):
			edge.append(g.vertices[j*49+(8 if s>0 else 40)]*Vector3(1.001,1,1.001))
		g.pipe(edge,.0029,GOLD,g.PLAIN,6)
		var shoulder := []
		for j in range(18,13,-1):
			shoulder.append(g.vertices[j*49+(6 if s>0 else 42)]*Vector3(1.001,1,1.001))
		g.pipe(shoulder,.003,GOLD)
	# Zip, neck and high collar.
	g.loft([[.413,.067,.065],[.47,.065,.068],[.54,.061,.064,.035],[.58,.063,.061,.046]],
		SKIN,24,g.PLAIN,func(p:Vector3,a:float,_j:int):
			return [p,SKIN.darkened(.12+.19*maxf(cos(a),0.)+.18*smoothstep(.49,.535,p.y))])
	g.loft([[.44,.091,.089],[.472,.088,.084],[.497,.079,.08],[.5,.075,.077],[.493,.069,.073]],
		INK,32,g.FABRIC)
	g.pipe([Vector3(0,.299,.14),Vector3(0,.36,.139),Vector3(0,.414,.12),
		Vector3(0,.45,.095),Vector3(0,.496,.079)],.0055,INK)
	g.pipe([Vector3(0,.467,.087),Vector3(0,.492,.082)],.0036,Color("#afa487"),g.METAL)
	return g.mesh()

## Unit length along Y; arm solver scales length only. Forearm ends in a ribbed cuff.
static func sleeve(forearm: bool) -> ArrayMesh:
	var g := Surface.new()
	var rings := [[-.12,.028],[-.08,.049],[.0,.059],[.08,.066],[.18,.067],[.28,.063],
		[.38,.06],[.5,.055],[.59,.05],[.66,.052],[.69,.046],[.71,.049],[.78,.046],
		[.82,.043],[.83,.045],[.86,.043],[.89,.041],[.99,.039],[1.,.037],[1.,.029]] if forearm else [
		[-.223,.013],[-.20,.043],[-.15,.065],[-.07,.08],[0.,.084],[.14,.085],
		[.32,.078],[.49,.075],[.61,.071],[.66,.066],[.72,.071],[.78,.067],
		[.81,.061],[.86,.066],[.95,.064],[1.,.063],[1.10,.054],[1.15,.035],[1.18,.004]]
	var rows := []
	for pair in rings: rows.append([pair[0],pair[1],pair[1]*1.03])
	g.loft(rows,NAVY,24,g.FABRIC,func(p:Vector3,a:float,j:int):
		var col := NAVY
		var ripple := .028*sin(3*a+float(j)*1.6)
		if j>6 and j<15:
			p.y += ripple
			col = NAVY.lerp(Color("#436286"),.39+.35*cos(3*a+float(j)*1.9))
		if forearm and j>=16: col = INK
		if not forearm and j<4: col = NAVY
		if forearm and j<6:
			col = NAVY.lerp(Color("#415579"),.4+.25*cos(2*a+float(j)))
		return [p,col])
	if not forearm:
		var piping := []
		for j in range(1,8):
			piping.append(g.vertices[25*j+4])
		g.pipe(piping,.0026,GOLD)
	return g.mesh()

static func seated() -> ArrayMesh:
	var g := Surface.new()
	var frame := Color("#272830")
	var steel := Color("#7c8486")
	g.oval(Vector3(0,.487,.017),Vector3(.195,.11,.149),PANTS,g.FABRIC,24)
	for s in [-1.,1.]:
		# Compact tubular folding seat with feet on the same plane as the soles.
		var x: float = s*.173
		for d in [-1.,1.]:
			var off: float = x+d*.011
			g.pipe([Vector3(off,.012,d*.172),Vector3(off,.379,-d*.147)],.010,frame,g.METAL)
			g.pipe([Vector3(off,.011,d*.18),Vector3(off,.037,d*.151)],.013,INK)
		g.pipe([Vector3(x,.381,-.147),Vector3(x,.381,.147)],.011,frame,g.METAL)
		g.pipe([Vector3(x,.189,-.002),Vector3(x+s*.026,.189,-.002)],.012,steel,g.METAL)
		g.pipe([Vector3(-.18,.38,.147*s),Vector3(.18,.38,.147*s)],.014,frame,g.METAL)
		leg(g,s)
	g.loft([[.368,.18,.138],[.379,.194,.156],[.39,.195,.156],[.406,.183,.142],[.408,.001,.001]],
		INK,36,g.FABRIC,func(p:Vector3,a:float,_j:int):
			p.x = signf(p.x)*pow(absf(sin(a)),.36)*(.001 if _j==4 else .193)
			p.z = signf(p.z)*pow(absf(cos(a)),.36)*(.001 if _j==4 else .158)
			return [p,Color("#24272d")])
	return g.mesh()

static func leg(g: RefCounted, s: float) -> void:
	var hip := Vector3(.10*s,.49,.017)
	var knee := Vector3(.242*s,.483,.429)
	var ankle := Vector3(.262*s,.1,.382-.052*s)
	var dir := knee-hip
	# A single bent trouser leg. Rings follow the shin, turn around the patella,
	# then converge towards the seat. Keep all folds continuous at the knee.
	var rings := [
		[-.025,.063,.065],[.002,.069,.071],[.017,.063,.062],[.029,.066,.065],
		[.039,.069,.069],[.053,.063,.063],[.066,.065,.065],[.10,.063,.067],
		[.174,.074,.077],[.238,.079,.084],[.264,.073,.077],[.283,.079,.08],
		[.303,.072,.078],[.317,.074,.08],[.335,.08,.086],[.355,.082,.086],
		[.376,.083,.084],[.397,.086,.081],[.418,.087,.081],[.439,.087,.084],
		[.46,.087,.087],[.48,.09,.089],[.504,.094,.092],[.522,.09,.09],
		[.548,.096,.093],[.59,.099,.096],[.68,.108,.105],[.77,.105,.104],
		[.85,.091,.095],[.91,.044,.058]]
	var low := knee.lerp(ankle,.228)
	var high := knee.lerp(hip,.205)
	var up := low.direction_to(knee)
	var back := high.direction_to(hip)
	g.loft(rings,PANTS,24,g.FABRIC,func(p:Vector3,a:float,j:int):
		var t := clampf((p.y-.30)/.18,0.,1.)
		var bend := low.lerp(knee,t).lerp(knee.lerp(high,t),t)
		bend += up*minf(p.y-.30,0.)+back*maxf(p.y-.48,0.)
		var tangent := up.slerp(back,t).normalized()
		var across := Vector3.RIGHT.slide(tangent).normalized()
		bend += across*p.x+across.cross(tangent)*p.z
		var fold := sin(2*a+.83*j)
		bend += tangent*fold*.007
		var dark := .04+.09*fold if j in [2,5,10,12,21,23] else 0.
		return [bend,PANTS.darkened(dark + .13*maxf(0.,-cos(a)))])
	# Cargo pocket, flap and stud on outer thigh.
	var pocket := Transform3D(Basis(Vector3.UP,.32*s),hip+dir*.56+Vector3(.087*s,-.015,-.03))
	g.loft([[-.067,.001,.062],[-.058,.022,.078],[.012,.022,.081],[.055,.019,.077],
		[.058,.009,.068]],PANTS,16,g.FABRIC,Callable(),pocket)
	g.loft([[.004,.001,.055],[.012,.009,.08],[.047,.009,.083],[.054,.006,.077]],
		Color("#58545a"),16,g.FABRIC,Callable(),pocket.translated_local(Vector3(.02*s,0,0)))
	g.oval(pocket*Vector3(.029*s,.028,.0),Vector3(.003,.005,.005),SHOE)
	var foot := Transform3D(Basis(Vector3.UP,s*.235),Vector3(ankle.x,0,ankle.z))
	g.loft([[.003,.05,.123,.063],[.009,.058,.14,.064],[.024,.061,.141,.064],[.032,.06,.14,.064]],
		Color("#d2c6b5"),28,g.PLAIN,Callable(),foot)
	g.loft([[.029,.059,.14,.065],[.054,.06,.137,.064],[.067,.057,.132,.062],
		[.074,.056,.124,.055],[.085,.053,.096,.031],[.112,.054,.076,.009],
		[.13,.048,.058,.006],[.122,.041,.052,.006]],SHOE,24,g.FABRIC,Callable(),foot)
	for i in 5:
		var z := .075+i*.012
		var y := .116-i*.007
		g.pipe([foot*Vector3(-.027,y-.015,z),foot*Vector3(0,y,z+.004),
			foot*Vector3(.027,y-.013,z+.009)],.0028,SEAM,g.PLAIN,6)
	g.pipe([foot*Vector3(s*.051,.035,-.018),foot*Vector3(s*.057,.066,.047),
		foot*Vector3(s*.056,.047,.105)],.004,SEAM)
