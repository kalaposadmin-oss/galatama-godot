extends Node3D
## First-person articulated rig using approved study geometry. No gameplay state.
const Angler = preload("res://scripts/arena/study/angler.gd")
const Grip = preload("res://scripts/arena/study/grip.gd")
const Outfit = preload("res://scripts/arena/study/outfit.gd")
const SPOOL_EXIT := Vector3(0,-.092,.051)
const ROD_ALIGNMENT := Transform3D(Basis(Vector3.UP,PI),Vector3.ZERO)
var parts: Dictionary = {}
var shared := ShaderMaterial.new()
var net_grasp := 0.0
var net_shaft: MeshInstance3D

func add_part(id: String, geometry: Mesh) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	item.name = id
	item.mesh = geometry
	item.material_override = shared
	item.layers = 2
	item.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(item)
	parts[id] = item
	return item

func _ready() -> void:
	shared.shader = Angler.SHADER
	shared.set_shader_parameter("atlas",Angler.ATLAS)
	add_part("Grip",Grip.tackle(true))
	add_part("Crank",Grip.crank())
	add_part("Rotor",Grip.bail())
	var upper := Outfit.sleeve(false)
	var lower := Outfit.sleeve(true)
	for i in 2:
		add_part("Upper%d"%i,upper)
		add_part("Lower%d"%i,lower)
		add_part("Hand%d"%i,Grip.hand(i==1))
	var shaft := CylinderMesh.new()
	shaft.top_radius = .012
	shaft.bottom_radius = .018
	shaft.height = 1.
	shaft.radial_segments = 10
	shaft.rings = 0
	net_shaft = add_part("NetShaft",shaft)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Grip.CARBON
	mat.roughness = .7
	net_shaft.material_override = mat
	net_shaft.layers = 1
	net_shaft.hide()

static func rod_frame(handle_frame: Transform3D) -> Transform3D:
	return handle_frame * ROD_ALIGNMENT

func pose(handle_frame: Transform3D, crank_angle: float, rotor_angle: float,
		net_visible: bool, net_join: Vector3, dt: float) -> void:
	var rod := rod_frame(handle_frame)
	parts.Grip.transform = rod
	parts.Hand0.transform = rod
	var crank := rod*Transform3D(Basis(Vector3.RIGHT,crank_angle),Grip.SPINDLE)
	parts.Crank.transform = crank
	parts.Rotor.transform = rod*Transform3D(Basis(Vector3.BACK,rotor_angle),
		Vector3(0,-.092,-.01))
	var palm := Transform3D(rod.basis,crank*Grip.KNOB)
	net_grasp = move_toward(net_grasp,1. if net_visible else 0.,dt*5.)
	net_shaft.visible = net_visible
	if net_grasp > 0.:
		# Both hands follow the actual reel or net handle, not a canned motion loop.
		var grasp := Vector3(-.22,.93,.78)
		var direction := grasp.direction_to(net_join)
		var right := Vector3.UP.cross(direction).normalized()
		if right.length_squared()<.01:
			right = Vector3.RIGHT
		var net_frame := Transform3D(Basis(right,direction.cross(right),direction),grasp)
		palm = palm.interpolate_with(net_frame,smoothstep(0.,1.,net_grasp))
		palm.origin.y += .045*sin(PI*net_grasp)
	parts.Hand1.transform = palm
	if net_visible:
		var tail := palm.origin-palm.origin.direction_to(net_join)*.13
		var axis := net_join-tail
		var across := Vector3.RIGHT.slide(axis.normalized()).normalized()
		if across.length_squared()<.01:
			across = Vector3.FORWARD.slide(axis.normalized()).normalized()
		net_shaft.transform = Transform3D(Basis(across,axis,across.cross(axis.normalized())),tail+axis*.5)
	for i in 2:
		var side := 1. if i==0 else -1.
		var hand_frame: Transform3D = parts["Hand%d"%i].transform
		var wrist := hand_frame*(Grip.WRIST_R if i==0 else Grip.WRIST_L)
		var shoulder := Vector3(.205*side,1.26,1.01)
		# The left shoulder leans towards the reel when reaching across the body.
		# Limit the reach to real arm length while keeping the hand fixed on tackle.
		if shoulder.distance_to(wrist)>Angler.ARM+Angler.FORE-.008:
			shoulder = wrist.move_toward(shoulder,Angler.ARM+Angler.FORE-.008)
		var elbow := Angler.elbow_for(shoulder,wrist,side)
		parts["Upper%d"%i].transform = Angler.sleeve_frame(shoulder,elbow,side)
		parts["Lower%d"%i].transform = Angler.sleeve_frame(elbow,wrist,side)
