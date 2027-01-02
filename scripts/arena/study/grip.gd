extends RefCounted
## Hand contacts in rod space. The crank drives the left hand, never the reverse.
const Surface = preload("res://scripts/arena/study/surface.gd")
const SPINDLE := Vector3(0,-.092,-.071)
const KNOB := Vector3(.102,-.025,-.045)
const WRIST_R := Vector3(-.050,.016,-.069)
const WRIST_L := Vector3(.057,.017,-.054)
const CARBON := Color("#222b30")
const EVA := Color("#171d21")
const GOLD := Color("#bc8b42")
const STEEL := Color("#848d93")
const SKIN := Color("#b67d5c")
const NAIL := Color("#c98e74")
const LINE := Color("#bfcdbd")
const TIP := Vector3(0,-.008,1.86)

static func hand(left: bool) -> ArrayMesh:
	var g := Surface.new()
	var sign_x := 1. if left else -1.
	var wrist := WRIST_L if left else WRIST_R
	var palm := Vector3(.026*sign_x,.008,-.011)
	g.pipe([wrist + Vector3(.016*sign_x,0,-.033),wrist,palm],
		.032,SKIN,g.PLAIN,16,[.033,.032,.03])
	g.oval(palm,Vector3(.026,.033,.056),SKIN,g.PLAIN,18,Basis(Vector3.UP,-sign_x*.34))
	# Four individually tapered fingers, curved around EVA or the crank knob.
	for i in 4:
		var z := .032-.020*i
		var d := 1.0-.055*absi(i-1)
		var curve := [Vector3(-.024,.01,z),Vector3(-.025,-.007,z+.001),
			Vector3(-.018,-.023*d,z+.003),Vector3(-.003,-.028*d,z+.003),
			Vector3(.013,-.024*d,z+.002),Vector3(.022,-.009*d,z),
			Vector3(.022,.001,z)]
		if left:
			curve = [Vector3(.033,.016,z),Vector3(.02,.021,z+.004),
				Vector3(.005,.024*d,z+.004),Vector3(-.009,.019*d,z+.004),
				Vector3(-.017,.007,z+.002),Vector3(-.015,-.006,z),
				Vector3(-.012,-.012,z)]
		g.pipe(curve,.01,SKIN,g.PLAIN,10,[.0115*d,.011*d,.0108*d,.0101*d,.0096*d,.009*d,.006*d])
		g.oval(curve[6],Vector3(.007,.007,.007)*d,SKIN,g.PLAIN,8)
		g.oval(curve[5]+Vector3(-.0072 if left else .0072,0,0),Vector3(.0017,.006,.0050)*d,NAIL,g.PLAIN,8)
	var thumb := [Vector3(-.034,.017,-.02),Vector3(-.029,.029,.001),
		Vector3(-.014,.032,.019),Vector3(.002,.028,.038),Vector3(.009,.024,.052)]
	if left:
		thumb = [Vector3(.036,.016,-.017),Vector3(.036,.004,.018),Vector3(.022,-.012,.034),
			Vector3(.005,-.013,.025),Vector3(-.006,-.008,.018)]
	g.pipe(thumb,.013,SKIN,g.PLAIN,12,[.019,.017,.013,.012,.008])
	g.oval(thumb[-1],Vector3(.009,.009,.009),SKIN)
	g.oval(thumb[-2]+Vector3(0,-.008 if left else .008,.004),Vector3(.006,.0016,.007),NAIL,g.PLAIN,12,Basis(Vector3.RIGHT,.25))
	return g.mesh()

static func ring(g:RefCounted, center: Vector3, radius:float, thickness:float, tint:Color, n:=20) -> void:
	var loop := []
	for k in n+1:
		var a := TAU*k/n
		loop.append(center+Vector3(sin(a),cos(a),0)*radius)
	g.pipe(loop,thickness,tint,g.METAL,6)

static func tackle(handle_only: bool = false) -> ArrayMesh:
	var g := Surface.new()
	if not handle_only:
		g.pipe([Vector3(0,0,-.31),Vector3(0,0,-.21),Vector3(0,0,.115),Vector3(0,0,.7),
			Vector3(0,0,1.34),Vector3(0,0,1.86)],.006,CARBON,g.PLAIN,14,[.013,.012,.008,.006,.0035,.00165])
	g.pipe([Vector3(0,0,-.314),Vector3(0,0,-.302),Vector3(0,0,-.147)],.018,EVA,g.FABRIC,18,[.017,.02,.016])
	g.pipe([Vector3(0,0,-.124),Vector3(0,0,.058),Vector3(0,0,.107)],.017,EVA,g.FABRIC,18,[.0175,.016,.011])
	for z in [-.302,-.149,-.118,.063,.108]:
		ring(g,Vector3(0,0,z),.017 if z<0 else (.015 if z<.1 else .010),.0018,GOLD)
	if not handle_only:
		var previous := Vector3(.0,-.061,.033)
		for i in 7:
			var z: float = [.39,.77,1.1,1.37,1.59,1.75,1.86][i]
			var radius: float = [.015,.012,.009,.007,.006,.005,.004][i]
			var guide := Vector3(0,-radius*2,z)
			g.pipe([Vector3(0,0,z-.025),guide+Vector3.UP*radius,Vector3(0,0,z)],.0014,STEEL,g.METAL,5)
			ring(g,guide,radius,.0013,STEEL,12)
			g.pipe([previous,guide],.00055,LINE,g.PLAIN,4)
			previous = guide
	g.pipe([Vector3(0,-.009,-.073),Vector3(0,-.035,-.071),SPINDLE],.01,STEEL,g.METAL,12,[.011,.008,.016])
	g.oval(SPINDLE,Vector3(.035,.037,.054),CARBON,g.METAL,22)
	g.pipe([SPINDLE,SPINDLE+Vector3(0,0,.068)],.021,STEEL,g.METAL,18)
	g.pipe([Vector3(0,-.092,-.032),Vector3(0,-.092,.034)],.034,Color("#686f57"),g.PLAIN,28)
	for i in 12:
		ring(g,Vector3(0,-.092,-.015+i*.004),.034,.00065,Color("#969a71"),24)
	for z in [-.032,-.021,.034]:
		ring(g,Vector3(0,-.092,z),.037,.0045,GOLD,28)
	g.pipe([Vector3(0,-.092,.031),Vector3(0,-.092,.043),Vector3(0,-.092,.051)],
		.037,CARBON,g.METAL,24,[.039,.022,.017])
	return g.mesh()

static func bail() -> ArrayMesh:
	var g := Surface.new()
	var path := [Vector3(-.024,0,-.045)]
	for i in 25:
		var a := PI*i/24.
		path.append(Vector3(-.049*cos(a),.036*sin(a),.06*sin(a)))
	path.append(Vector3(.024,0,-.045))
	g.pipe(path,.0021,STEEL,g.METAL,8)
	for s in [-1.,1.]:
		g.pipe([Vector3(.022*s,0,-.051),Vector3(.05*s,0,0)],.008,CARBON,g.METAL,10)
		g.oval(Vector3(.05*s,0,0),Vector3.ONE*.0085,GOLD,g.METAL)
	return g.mesh()

static func crank() -> ArrayMesh:
	var g := Surface.new()
	g.pipe([Vector3(-.038,0,0),Vector3(.051,0,0),Vector3(.063,-.016,-.024),
		Vector3(.068,KNOB.y,KNOB.z),KNOB],.006,GOLD,g.METAL,12,[.012,.01,.007,.006,.005])
	g.oval(KNOB,Vector3(.026,.013,.029),EVA,g.PLAIN,16)
	return g.mesh()

static func landing_net() -> ArrayMesh:
	var g := Surface.new()
	var cord := Color("#315b56")
	g.pipe([Vector3(0,0,-.13),Vector3(0,0,.19),Vector3(0,0,.75)],.012,CARBON,g.PLAIN,12,[.017,.014,.009])
	g.pipe([Vector3(0,0,.70),Vector3(0,0,.756)],.013,GOLD,g.METAL,10)
	var prev := []
	for j in 8:
		var path := []
		for i in 33:
			var a := TAU*(i+(j%2)*.5)/32
			var r := 1.-.93*pow(j/7.,2.2)
			var p := Vector3(.196*r*sin(a),-.04*j,.98+.23*r*cos(a))
			path.append(p)
			if j and i<32:
				g.pipe([prev[i],p],.0011,cord,g.PLAIN,4)
		g.pipe(path,.008 if not j else .0011,STEEL if not j else cord,g.PLAIN,6)
		prev = path
	return g.mesh()
