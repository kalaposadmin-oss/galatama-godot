extends Node3D
## Preview-only articulated angler. No physics, inventory, NPC or FishingSim state.
const Portrait = preload("res://scripts/arena/study/portrait.gd")
const Outfit = preload("res://scripts/arena/study/outfit.gd")
const Grip = preload("res://scripts/arena/study/grip.gd")
const ATLAS = preload("res://assets/arena_atlas.webp")
const SHADER = preload("res://shaders/angler_study.gdshader")
const SHOULDER := Vector3(.206,.388,0)
const HIP := Vector3(0,.504,-.006)
const ARM := .315
const FORE := .266
const PERIOD := 16.0
const CUES := [0.,3.05,5.8,7.55,11.65]
const TITLES := ["Menunggu","Lempar","Sentak","Gulung","Serok"]
var parts := {}
var shared := ShaderMaterial.new()
var phase := 0
var wrists: Array[Vector3] = [Vector3.ZERO,Vector3.ZERO]
var pickup := 0.
## Optional scene-local source: share approved mesh/material instances without rebuilding.
var geometry_source: Node3D

func add_part(part: String, geometry: ArrayMesh) -> void:
	var item := MeshInstance3D.new()
	item.name = part
	item.mesh = geometry
	item.material_override = shared
	item.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parts[part] = item
	add_child(item)

func _ready() -> void:
	if is_instance_valid(geometry_source):
		shared = geometry_source.shared
		for part in geometry_source.parts:
			add_part(part,geometry_source.parts[part].mesh)
		pose(0.)
		return
	shared.shader = SHADER
	shared.set_shader_parameter("atlas",ATLAS)
	add_part("Seat",Outfit.seated())
	add_part("Torso",Outfit.jersey())
	add_part("Head",Portrait.build())
	add_part("Rod",Grip.tackle())
	add_part("Crank",Grip.crank())
	add_part("Rotor",Grip.bail())
	add_part("Net",Grip.landing_net())
	var upper := Outfit.sleeve(false)
	var lower := Outfit.sleeve(true)
	for i in 2:
		add_part("Upper%d"%i,upper)
		add_part("Lower%d"%i,lower)
		add_part("Hand%d"%i,Grip.hand(i==1))
	pose(0.)

static func weight(t: float, a: float, b: float, c: float, d: float) -> float:
	return smoothstep(a,b,t)*(1.-smoothstep(c,d,t))

## Sample from absolute time, so seek, pause and test playback are identical.
func pose(seconds: float) -> void:
	var t := fposmod(seconds, PERIOD)
	phase = CUES.bsearch(t,false)-1
	var breath := sin(TAU*t*4./PERIOD)
	var cast := weight(t,3.06,3.84,3.91,4.33)
	var forward := weight(t,3.92,4.35,4.44,5.09)
	var strike := weight(t,5.94,6.26,6.48,7.49)
	var fight := weight(t,6.37,7.43,11.45,12.22)
	var effort := sin(5.2*t)*fight
	var reach := weight(t,11.66,12.64,14.28,15.55)
	var lift := weight(t,13.1,13.88,14.12,14.8)
	var torso := Transform3D(Basis(Vector3.RIGHT, .32+.01*breath-.18*cast+.09*forward
		-.14*strike-.055*fight+.12*reach-.05*lift),HIP)
	parts.Torso.transform = torso
	var eye := torso*Vector3(0,.611,.034)
	parts.Head.transform = Transform3D(Basis(Vector3.UP,.03*sin(t*PI*.5)+.34*reach)*
		Basis(Vector3.RIGHT,.048+.012*breath-.12*strike+.22*reach-.08*lift),eye)
	var raise := .052+.018*breath+1.52*cast-.15*forward+.92*strike+.51*fight+.103*effort+.85*reach
	var grip := Vector3(-.038-.112*reach,.704+.006*breath+.27*cast+.218*strike+.088*fight
		+.023*effort+.13*reach,.631-.245*cast+.047*forward-.144*strike-.052*fight-.06*reach)
	var rod := Transform3D(Basis(Vector3.UP,-.06-.16*reach+.052*effort)*Basis(Vector3.RIGHT,-raise),grip)
	parts.Rod.transform = rod
	var angle := smoothstep(7.05,11.68,t)*TAU*5.
	var crank := rod*Transform3D(Basis(Vector3.RIGHT,angle),Grip.SPINDLE)
	parts.Crank.transform = crank
	parts.Rotor.transform = rod*Transform3D(Basis(Vector3.BACK,4.*angle),Vector3(0,-.092,-.01))
	var knob := crank*Grip.KNOB
	# Reach out to the left for the net, then restore both contacts before looping.
	var rack := Vector3(.445,.531,.412)
	var dip := weight(t,12.35,13.18,13.88,14.58)
	pickup = weight(t,11.62,12.31,14.66,15.52)
	var net := Transform3D(Basis(Vector3.UP,-.21*dip)*Basis(Vector3.RIGHT,.24+.055*dip-.38*lift),
		rack+Vector3(-.177*dip,.037*dip+.13*lift,.205*dip))
	parts.Net.transform = net
	parts.Net.visible = t>11.55 and t<15.62
	var crank_grasp := Transform3D(Basis(Vector3.RIGHT,-raise*.34),knob)
	var palm := crank_grasp.interpolate_with(net,pickup)
	palm.origin.y += .119*sin(PI*pickup)
	parts.Hand0.transform = rod
	parts.Hand1.transform = palm
	wrists[0] = rod*Grip.WRIST_R
	wrists[1] = palm*Grip.WRIST_L
	for i in 2:
		var side := -1. if i==0 else 1.
		solve_arm(i,torso*(SHOULDER*Vector3(side,1,1)),wrists[i],side)

## Two-link IK. Elbow pole keeps forearms out of the knees during crank rotation.
func solve_arm(i: int, shoulder: Vector3, wrist: Vector3, side: float) -> void:
	var elbow := elbow_for(shoulder,wrist,side)
	parts["Upper%d"%i].transform = sleeve_frame(shoulder,elbow,side)
	parts["Lower%d"%i].transform = sleeve_frame(elbow,wrist,side)

static func elbow_for(shoulder: Vector3, wrist: Vector3, side: float) -> Vector3:
	var v := wrist-shoulder
	var distance := v.length()
	var along := clampf((ARM*ARM-FORE*FORE+distance*distance)/maxf(2.*distance,.00001),-ARM,ARM)
	var pole := Vector3(side*.57,-1,-.55).slide(v.normalized()).normalized()
	return shoulder+v.normalized()*along+pole*sqrt(maxf(0.,ARM*ARM-along*along))

static func sleeve_frame(start: Vector3, end: Vector3, side: float) -> Transform3D:
	var axis := (end-start).normalized()
	var outer := Vector3(side,0,0).slide(axis).normalized()
	return Transform3D(Basis(outer,end-start,outer.cross(axis)),start)
