extends Node3D

const Sim = preload("res://scripts/fishing_sim.gd")
const Fish = preload("res://scripts/fish_model.gd")
const HUD = preload("res://scripts/fishing_hud.gd")
var sim := Sim.new()
var camera: Camera3D
var zoom_camera: Camera3D
var zoom_view: SubViewport
var zoom_refresh_timer := 0.0
var visual_elapsed := 0.0
var mobile_web := false
var warmup_active := false
var visual_hz := 60.0
var last_visual_phase := ""
var curve_indices: Dictionary = {}
var curve_circle: Dictionary = {}
var hud: Control
var pond_mat: ShaderMaterial
var rod: MeshInstance3D
var line: MeshInstance3D
var leader: MeshInstance3D
var rod_feed: MeshInstance3D
var handle: Node3D
var reel_wheel: Node3D
var spool_body: Node3D
var crank_angle:=0.0
var spool_angle:=0.0
var bobber: Node3D
var bait: Node3D
var fish_obj: Node3D
var net_obj: Node3D
var target: MeshInstance3D
var rings: Array[MeshInstance3D] = []
var rod_mat: StandardMaterial3D
var line_mat: StandardMaterial3D
var gold_mat: StandardMaterial3D
var active := {}
var stick := Vector2.ZERO
var paused := false
var book_open := false
var help := true
var cast_start := 0.0
var cast_max := 0.0
var cast_swing := 0.0
var space_reel := false
var sound_on := true
var haptics_enabled := true
var last_taste_pulse := -1
var fight_pulse_at := -100.0
var previous_payout := false
var previous_danger := false
var previous_fight_move := ""
var sound_player: AudioStreamPlayer
var splash_sound: AudioStreamWAV
var click_sound: AudioStreamWAV
var strike_sound: AudioStreamWAV
var sound_tick := 0.0
var touch_reel := 0.0
var keyboard_charge := false
var reel_angle := 0.0
var previous_lele_signal := false
var last_phase := ""
var t := 0.0

func material(c: Color, metallic: float=0.0, roughness: float=0.7, unlit: bool=false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color=c
	m.metallic=metallic
	m.roughness=roughness
	m.cull_mode=BaseMaterial3D.CULL_DISABLED
	if unlit:
		m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	return m

func mesh_node(parent: Node3D, mesh: Mesh, mat: Material, p: Vector3=Vector3.ZERO) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh=mesh
	n.material_override=mat
	n.position=p
	parent.add_child(n)
	return n

func box(parent: Node3D, p: Vector3, size: Vector3, mat: Material) -> MeshInstance3D:
	var m := BoxMesh.new()
	m.size=size
	return mesh_node(parent,m,mat,p)

func sphere(parent: Node3D, p: Vector3, size: Vector3, mat: Material) -> MeshInstance3D:
	var m:=SphereMesh.new()
	m.radius=0.5
	m.height=1
	m.radial_segments=20
	m.rings=10
	var n:=mesh_node(parent,m,mat,p)
	n.scale=size
	return n

func tube(parent: Node3D, p: Vector3, q: Vector3, r: float, mat: Material, r2: float=-1) -> MeshInstance3D:
	var m := CylinderMesh.new()
	m.top_radius=r if r2<0 else r2
	m.bottom_radius=r
	m.height=p.distance_to(q)
	m.radial_segments=16
	var n:=mesh_node(parent,m,mat,(p+q)*0.5)
	n.quaternion=Quaternion(Vector3.UP,(q-p).normalized())
	return n

func ring(parent: Node3D, p: Vector3, inner: float, outer: float, mat: Material) -> MeshInstance3D:
	var m:=TorusMesh.new()
	m.inner_radius=inner
	m.outer_radius=outer
	m.rings=24
	m.ring_segments=8
	return mesh_node(parent,m,mat,p)

func _ready() -> void:
	mobile_web = OS.has_feature("web") and OS.has_feature("mobile")
	if OS.has_feature("web"):
		mobile_web = mobile_web or bool(JavaScriptBridge.eval("matchMedia('(pointer: coarse)').matches"))
	if mobile_web:
		# Keep mobile render cost stable; the adaptive 0.55/0.70 switching made
		# frame pacing oscillate after the browser warmed up.
		visual_hz = 30.0
		get_viewport().scaling_3d_scale = 0.55
	build_world()
	build_tackle()
	build_zoom()
	build_sounds()
	var layer := CanvasLayer.new()
	add_child(layer)
	hud=HUD.new()
	layer.add_child(hud)
	hud.game=self
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.zoom_texture=zoom_view.get_texture()
	hud.queue_redraw()
	update_visuals(0.0)
	if OS.has_feature("web"):
		warmup_active = true
		call_deferred("warmup_first_fight")
	print("GALATAMA v0.0.9: training scene ready")

func warmup_first_fight() -> void:
	# Prime the actual fish, material and both real cameras, not a disposable copy.
	# The opaque pond floor at y=-1.88 hides the fish throughout this single frame.
	var hidden_pos := Vector3(0,-2.25,-7.0)
	fish_obj.pose_at(hidden_pos,Vector3.FORWARD,0.0,0.8,1.0)
	fish_obj.show()
	zoom_camera.position=camera.position
	zoom_camera.look_at(hidden_pos,Vector3.UP)
	zoom_camera.fov=12.0
	zoom_view.render_target_update_mode=SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	fish_obj.hide()
	zoom_view.render_target_update_mode=SubViewport.UPDATE_DISABLED
	warmup_active = false
	update_visuals(0.0)
	print("GALATAMA: real fight assets warmed")

func build_world() -> void:
	var env:=WorldEnvironment.new()
	env.environment=Environment.new()
	env.environment.background_mode=Environment.BG_COLOR
	env.environment.background_color=Color(0.52,0.69,0.76)
	env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color=Color(0.86,0.91,0.78)
	env.environment.ambient_light_energy=0.92
	env.environment.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	add_child(env)
	var light:=DirectionalLight3D.new()
	light.rotation_degrees=Vector3(-51,-32,0)
	light.light_color=Color(1.0,0.91,0.73)
	light.light_energy=1.5
	add_child(light)
	camera=Camera3D.new()
	add_child(camera)
	camera.position=Vector3(0,1.48,1.70)
	camera.look_at(Vector3(0,0.20,-7.5))
	camera.fov=52
	camera.near=0.045
	camera.far=80
	camera.current=true
	var shore:=QuadMesh.new()
	shore.size=Vector2(58,19.9)
	var sm:=ShaderMaterial.new()
	sm.shader=preload("res://shaders/bank.gdshader")
	sm.set_shader_parameter("shore",preload("res://assets/shore.png"))
	mesh_node(self,shore,sm,backdrop_position())
	var water:=PlaneMesh.new()
	water.size=Vector2(30,24)
	pond_mat=ShaderMaterial.new()
	pond_mat.shader=preload("res://shaders/pond.gdshader")
	pond_mat.set_shader_parameter("shore",preload("res://assets/shore.png"))
	mesh_node(self,water,pond_mat,Vector3(0,0,-11.45))
	# A muted bottom makes the semitransparent surface show depth instead of sky.
	var bottom:=PlaneMesh.new()
	bottom.size=Vector2(30,24)
	mesh_node(self,bottom,material(Color(.105,.21,.16),0,1,true),Vector3(0,-1.88,-11.45))
	build_bank()

func backdrop_position() -> Vector3:
	return Vector3(0,9.95,-23.0)

func build_bank() -> void:
	var wood:=material(Color(0.30,0.22,0.14),0,0.95)
	var wood2:=material(Color(0.40,0.30,0.19),0,0.87)
	var wood3:=material(Color(0.25,0.18,0.12),0,0.95)
	for j in range(12):
		box(self,Vector3(0,0.15,0.48+j*0.25),Vector3(5.3,0.12,0.24),wood if j%3==0 else wood2)
	box(self,Vector3(0,0.13,0.3),Vector3(5.5,0.20,0.17),wood3)
	box(self,Vector3(-2.48,1.6,0.69),Vector3(0.17,3.15,0.17),wood)
	box(self,Vector3(2.48,1.6,0.69),Vector3(0.17,3.15,0.17),wood)
	var stone:=material(Color(0.27,0.29,0.23))
	box(self,Vector3(0,-0.65,0.55),Vector3(5.6,1.05,0.48),stone)

func build_tackle() -> void:
	rod_mat=material(Color(0.075,0.105,0.11),0.52,0.31)
	gold_mat=material(Color(0.88,0.64,0.24),0.72,0.30)
	line_mat=material(Color(0.82,0.91,0.78),0,0.95,true)
	rod=mesh_node(self,ArrayMesh.new(),rod_mat)
	line=mesh_node(self,ArrayMesh.new(),line_mat)
	leader=mesh_node(self,ArrayMesh.new(),line_mat)
	rod_feed=mesh_node(self,ArrayMesh.new(),line_mat)
	handle=Node3D.new()
	add_child(handle)
	var black:=material(Color(0.075,0.082,0.079),0,0.88)
	var metal:=material(Color(0.24,0.28,0.28),0.8,0.29)
	tube(handle,Vector3(0,0,0.24),Vector3(0,0,-0.32),0.040,black,0.033)
	tube(handle,Vector3(0,0,-0.31),Vector3(0,0,-0.34),0.043,gold_mat)
	tube(handle,Vector3(0,0,0.21),Vector3(0,0,0.25),0.043,gold_mat)
	# Spinning reel with visible spool and crank connected to grip.
	tube(handle,Vector3(0,-0.025,-0.07),Vector3(0,-0.15,-0.07),0.027,metal,0.037)
	sphere(handle,Vector3(0,-0.18,-0.04),Vector3(0.16,0.19,0.18),metal)
	tube(handle,Vector3(0,-0.18,-0.11),Vector3(0,-0.18,-0.26),0.078,metal)
	var spool:=material(Color(0.30,0.45,0.32),0.3,0.45)
	spool_body=Node3D.new()
	handle.add_child(spool_body)
	spool_body.position=Vector3(0,-.18,-.28)
	tube(spool_body,Vector3(0,0,.060),Vector3(0,0,-.060),.064,spool)
	tube(spool_body,Vector3(0,0,-.060),Vector3(0,0,-.080),.077,gold_mat)
	tube(spool_body,Vector3(0,0,.075),Vector3(0,0,.059),.078,gold_mat)
	for i in range(5):
		var mark_angle:=TAU*i/5.0
		sphere(spool_body,Vector3(cos(mark_angle)*.059,sin(mark_angle)*.059,-.081),Vector3(.012,.012,.006),black)
	var bail:=ring(handle,Vector3(0,-0.18,-0.265),0.091,0.099,metal)
	bail.rotation.x=PI/2
	reel_wheel=Node3D.new()
	handle.add_child(reel_wheel)
	reel_wheel.position=Vector3(0.075,-0.18,-0.02)
	tube(reel_wheel,Vector3.ZERO,Vector3(0.10,0,0),0.018,metal)
	tube(reel_wheel,Vector3(0.10,0,0),Vector3(0.10,0.09,0.035),0.015,metal)
	sphere(reel_wheel,Vector3(0.13,0.09,0.035),Vector3(0.088,0.045,0.05),black)
	for i in range(5):
		rings.append(ring(self,Vector3.ZERO,0.013-i*0.0018,0.017-i*0.0018,metal))
	bobber=Node3D.new()
	add_child(bobber)
	var red:=material(Color(0.98,0.18,0.08),0.05,0.32,true)
	var yellow:=material(Color(0.98,0.80,0.12),0.05,0.36,true)
	var lower:=material(Color(0.10,0.28,0.13),0.0,0.6)
	tube(bobber,Vector3(0,-0.10,0),Vector3(0,0.005,0),0.011,lower,0.024)
	tube(bobber,Vector3(0,0.005,0),Vector3(0,0.062,0),0.024,yellow,0.018)
	tube(bobber,Vector3(0,0.062,0),Vector3(0,0.144,0),0.018,red,0.012)
	tube(bobber,Vector3(0,0.144,0),Vector3(0,0.177,0),0.012,red,0.004)
	bait=Node3D.new()
	add_child(bait)
	sphere(bait,Vector3.ZERO,Vector3(0.033,0.025,0.032),material(Color(0.62,0.40,0.14)))
	# One physical fish node used until the final result.
	fish_obj=Fish.new()
	add_child(fish_obj)
	fish_obj.hide()
	net_obj=Node3D.new()
	add_child(net_obj)
	var netmat:=material(Color(0.20,0.38,0.30),0.05,0.85)
	var rim:=ring(net_obj,Vector3.ZERO,0.34,0.36,metal)
	rim.scale=Vector3(1.0,1.0,1.25)
	tube(net_obj,Vector3(0,0,0.43),Vector3(0,0,1.60),0.022,black)
	for i in range(24):
		var a:=TAU*i/24.0
		var b:=TAU*(i+1)/24.0
		var p:=Vector3(cos(a)*0.34,0,sin(a)*0.43)
		var q:=Vector3(cos(a)*0.21,-0.16,sin(a)*0.25)
		var r:=Vector3(cos(a)*0.06,-0.26,sin(a)*0.07)
		tube(net_obj,p,q,0.003,netmat)
		tube(net_obj,q,r,0.003,netmat)
		tube(net_obj,q,Vector3(cos(b)*0.21,-0.16,sin(b)*0.25),0.003,netmat)
		tube(net_obj,r,Vector3(cos(b)*0.06,-0.26,sin(b)*0.07),0.003,netmat)
	net_obj.hide()
	var target_mat:=material(Color(0.96,0.80,0.39),0,0.6,true)
	target=ring(self,Vector3.ZERO,0.25,0.267,target_mat)

func build_zoom() -> void:
	zoom_view=SubViewport.new()
	zoom_view.size=Vector2i(240,135) if mobile_web else Vector2i(320,180)
	zoom_view.world_3d=get_world_3d()
	zoom_view.render_target_update_mode=SubViewport.UPDATE_DISABLED
	zoom_view.msaa_3d=Viewport.MSAA_DISABLED
	add_child(zoom_view)
	zoom_camera=Camera3D.new()
	zoom_view.add_child(zoom_camera)
	zoom_camera.near=0.03
	zoom_camera.far=70
	zoom_camera.current=true
	zoom_camera.position=camera.position

# Parallel transport is approximated with a stable up reference for slender tubes.
func tube_indices(count: int, sides: int) -> PackedInt32Array:
	var key := Vector2i(count,sides)
	if not curve_indices.has(key):
		var indices := PackedInt32Array()
		indices.resize((count-1)*sides*6)
		var k := 0
		for i in range(count-1):
			for j in range(sides):
				var a := i*sides+j
				var b := i*sides+(j+1)%sides
				var c := a+sides
				var d := b+sides
				indices[k]=a
				indices[k+1]=c
				indices[k+2]=b
				indices[k+3]=b
				indices[k+4]=c
				indices[k+5]=d
				k+=6
		curve_indices[key]=indices
	return curve_indices[key]

func tube_circle(sides: int) -> PackedVector2Array:
	if not curve_circle.has(sides):
		var circle := PackedVector2Array()
		circle.resize(sides)
		for j in range(sides):
			var angle := TAU*j/sides
			circle[j]=Vector2(cos(angle),sin(angle))
		curve_circle[sides]=circle
	return curve_circle[sides]

func curve_mesh(mesh: ArrayMesh, points: Array[Vector3], first: float, last: float, sides: int=6) -> void:
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	verts.resize(points.size()*sides)
	normals.resize(points.size()*sides)
	var circle := tube_circle(sides)
	for i in range(points.size()):
		var dir: Vector3
		if i==0:
			dir=(points[1]-points[0]).normalized()
		elif i==points.size()-1:
			dir=(points[i]-points[i-1]).normalized()
		else:
			dir=(points[i+1]-points[i-1]).normalized()
		if dir.length_squared()<0.01:
			dir=Vector3.FORWARD
		var u:=dir.cross(Vector3.UP)
		if u.length_squared()<0.01:
			u=dir.cross(Vector3.RIGHT)
		u=u.normalized()
		var v:=dir.cross(u).normalized()
		var radius:=lerpf(first,last,i/float(points.size()-1))
		for j in range(sides):
			var normal := u*circle[j].x+v*circle[j].y
			var index := i*sides+j
			verts[index]=points[i]+normal*radius
			normals[index]=normal
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_INDEX] = tube_indices(points.size(),sides)
	# Keep the same render resource and replace only its geometry. Recreating an
	# ArrayMesh every frame caused avoidable WebGL allocation and cleanup spikes.
	mesh.clear_surfaces()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)

func bez(a: Vector3,b: Vector3,c: Vector3,x: float) -> Vector3:
	return a.lerp(b,x).lerp(b.lerp(c,x),x)

func line_curve(a: Vector3,b: Vector3,slack: float,segments: int,underwater: bool=false) -> Array[Vector3]:
	var points: Array[Vector3]=[]
	var dist:=a.distance_to(b)
	# Approximate physical sag from excess length, zero at either endpoint.
	var sag:=clampf(sqrt(maxf(0.0,0.42*dist*slack)),0.0,1.2)
	if underwater:
		sag*=0.32
	for i in range(segments+1):
		var u:=float(i)/segments
		var envelope:=sin(PI*u)
		var motion: float = (.006+.012*sim.payout_rate)*sin(sim.clock*22-u*18)*clampf(sim.tension/7,0,1)
		var wind:=sim.current.x*2.5*sag
		if sim.phase == "casting" and not underwater:
			wind += .10 * sim.power * sin(sim.elapsed*8.0-u*4.0) * exp(-sim.elapsed*1.5)
		var p:=a.lerp(b,u)+Vector3((.10*sag*sin(u*PI+sim.clock*.8)+wind)+motion,-sag,motion*.4)*envelope
		if not underwater and sim.phase not in ["ready","charging","casting","landing"] and b.y < 0.3 and u>0.24:
			p.y=maxf(p.y,-0.012) if b.y>=0 else p.y
		points.append(p)
	return points

func update_visuals(dt: float) -> void:
	var a:=Sim.BASE
	var b:=sim.rod_tip
	var mid:=a.lerp(b,0.48)+Vector3.UP*(sim.bend*0.92+0.04)
	if sim.phase=="fight":
		var pull: Vector3 = (sim.fish-a).normalized()
		mid -= Vector3(pull.x,0,pull.z)*sim.bend*.18
	var pts: Array[Vector3]=[]
	var rod_segments := 12 if mobile_web else 19
	for i in range(rod_segments+1):
		pts.append(bez(a,mid,b,float(i)/rod_segments))
	curve_mesh(rod.mesh as ArrayMesh,pts,0.023,0.0034,6 if mobile_web else 8)
	var handle_dir: Vector3=(mid-a).normalized()
	handle.position=a
	if handle_dir.length_squared()>0.1:
		handle.look_at(a+handle_dir,Vector3.UP)
	reel_angle+=dt*(sim.reel_rate*12.0-sim.payout_rate*6.5)
	crank_angle+=dt*sim.reel_rate*12.0
	spool_angle+=dt*sim.payout_rate*15.0
	reel_wheel.rotation.x=crank_angle
	spool_body.rotation.z=spool_angle
	for i in range(rings.size()):
		var u:=0.25+i*0.165
		var p:=bez(a,mid,b,u)
		var dir: Vector3=(bez(a,mid,b,minf(u+0.015,1))-p).normalized()
		rings[i].position=p-Vector3.UP*(0.019-i*0.0018)
		rings[i].quaternion=Quaternion(Vector3.UP,dir)
	var guide_points: Array[Vector3]=[handle.to_global(Vector3(0,-0.18,-0.34))]
	for guide in rings:
		guide_points.append(guide.position)
	guide_points.append(b)
	curve_mesh(rod_feed.mesh as ArrayMesh,guide_points,0.0017,0.0017,4)
	bobber.position=sim.bob
	bobber.rotation=Vector3(sim.float_tilt.x,0,sim.float_tilt.y)
	bait.position=sim.hook
	bait.visible=sim.phase in ["ready","charging","casting","settle"]
	var slack:=maxf(sim.line_length-b.distance_to(sim.bob)-sim.bob.distance_to(sim.hook),0.0)
	if sim.phase=="casting":
		slack+=.08+.18*sim.power*exp(-sim.elapsed*1.8)
	var air_points:=line_curve(b,sim.bob,slack,14 if mobile_web else 26)
	curve_mesh(line.mesh as ArrayMesh,air_points,0.0024,0.0027,4)
	var leader_points := line_curve(sim.bob,sim.hook,slack*0.32,6 if mobile_web else 10,true)
	if sim.lele_slot >= 0 and sim.phase in ["settle","wait","approach","taste","bite"]:
		leader_points.clear()
		var count := 12 if mobile_web else 18
		var bow := sim.lele_leader_bow()
		for i in range(count+1):
			var u := float(i)/count
			var point := sim.bob.lerp(sim.hook,u)
			point.x += sin(PI*u)*bow
			point.y = maxf(point.y,-sim.lele_bottom)
			leader_points.append(point)
	curve_mesh(leader.mesh as ArrayMesh,leader_points,0.0018,0.0018,4)
	fish_obj.visible=sim.fish_visible
	if sim.fish_visible:
		fish_obj.set_species("Lele" if sim.lele_slot >= 0 else "Nila")
		var dir:=sim.fish_heading
		var swim: float = (.24+sim.effort*.92) if sim.phase=="fight" else (.31*(1.0-smoothstep(.70,2.35,sim.elapsed))+.06 if sim.phase=="landing" else .06)
		fish_obj.pose_at(sim.fish,dir,sim.clock,swim,0.86+sim.fish_weight*0.32)
	net_obj.visible=sim.ready_to_net() or sim.phase=="landing" or (sim.phase=="result" and sim.result_ok)
	if net_obj.visible:
		var net_dir: Vector3 = sim.net_heading if sim.phase in ["landing","result"] else Vector3(sim.fish_heading.x,0,sim.fish_heading.z).normalized()
		var net_pos: Vector3 = sim.net_position if sim.phase in ["landing","result"] else sim.fish-net_dir*.20+Vector3.DOWN*.09
		net_obj.position=net_pos
		if net_dir.length_squared()>.1:
			net_obj.look_at(net_pos+net_dir,Vector3.UP)
	target.visible=sim.phase in ["ready","charging"]
	target.position=sim.aim+Vector3.UP*0.018
	var zoom_on: bool=sim.phase not in ["ready","charging","casting","result","landing"]
	var trophy: bool=sim.phase=="result" and sim.result_ok
	var zoom_active: bool = zoom_on or trophy
	if zoom_active:
		zoom_refresh_timer-=dt
		if mobile_web and sim.phase=="fight" and last_visual_phase!="fight":
			# Main view and HUD react immediately; retain the last float image
			# for one visual tick to avoid rendering both cameras on the strike.
			zoom_view.render_target_update_mode=SubViewport.UPDATE_DISABLED
			zoom_refresh_timer=0.0
		elif sim.phase!=last_visual_phase or zoom_refresh_timer<=0.0:
			zoom_view.render_target_update_mode=SubViewport.UPDATE_ONCE
			zoom_refresh_timer= (0.033 if sim.phase in ["bite","taste"] else 0.067) if mobile_web else 0.033
		else:
			zoom_view.render_target_update_mode=SubViewport.UPDATE_DISABLED
	else:
		zoom_view.render_target_update_mode=SubViewport.UPDATE_DISABLED
		zoom_refresh_timer=0.0
	last_visual_phase=sim.phase
	if trophy:
		# The actual landed fish, photographed from its side in the same 3D world.
		var forward: Vector3=sim.net_heading
		var side: Vector3=forward.cross(Vector3.UP).normalized()
		var center: Vector3=sim.fish-forward*(.25*(.86+sim.fish_weight*.32))
		zoom_camera.position=center+side*1.05+Vector3.UP*.36+forward*.08
		zoom_camera.look_at(center,Vector3.UP)
		zoom_camera.fov=42.0
	else:
		zoom_camera.position=camera.position
		# During the fight the inset pans from the float to the surface wake.
		var focal: Vector3=sim.bob+Vector3.UP*.035
		var scale_view:=.36
		if sim.phase=="fight":
			focal=Vector3(sim.fish.x,.02,sim.fish.z)
			scale_view=.72
		if camera.position.distance_to(focal)>0.1:
			zoom_camera.look_at(focal,Vector3.UP)
			zoom_camera.fov=clampf(rad_to_deg(2*atan(scale_view/camera.position.distance_to(focal))),2.0,43.0)
	pond_mat.set_shader_parameter("viewer_world",camera.position)
	pond_mat.set_shader_parameter("splash_center",sim.impact_pos)
	pond_mat.set_shader_parameter("splash_age",maxf(0.0,sim.clock-sim.impact_time))
	pond_mat.set_shader_parameter("float_center",sim.bob)
	var ripple_strength := 0.95 if sim.phase=="bite" else (0.72 if sim.phase in ["taste","fight"] else 0.14)
	if sim.lele_slot >= 0 and sim.phase in ["taste","bite"]:
		ripple_strength = lerpf(.14,ripple_strength,sim.lele_signal())
	pond_mat.set_shader_parameter("float_ripple",ripple_strength)
	pond_mat.set_shader_parameter("t_sim",sim.clock)
	pond_mat.set_shader_parameter("fish_center",sim.fish)
	pond_mat.set_shader_parameter("wake_dir",Vector2(sim.fish_heading.x,sim.fish_heading.z))
	pond_mat.set_shader_parameter("wake_strength",clampf((1.0+sim.fish.y)*sim.effort*1.5,0,1) if sim.phase=="fight" else 0.0)
	pond_mat.set_shader_parameter("current_xz",Vector2(sim.current.x,sim.current.z))
	# A small, physical camera response to jerks, with a fixed horizon otherwise.
	var shake: float = (.002+.004*sim.effort)*clampf(sim.tension/8.0,0,1) if sim.phase=="fight" else 0.0
	if sim.phase=="casting":
		shake=.006*sim.power*exp(-sim.elapsed*7.0)
	camera.position=Vector3(0,1.48,1.70)+Vector3(sin(sim.clock*21)*shake,cos(sim.clock*17)*shake,0)
	camera.look_at(Vector3(0,.20,-7.5))
	update_sounds(dt)
	hud.queue_redraw()

func _physics_process(dt: float) -> void:
	if warmup_active or paused or book_open:
		return
	var key_x:=float(Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT))-float(Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT))
	var key_y:=float(Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN))-float(Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP))
	var control:=Vector2(key_x,key_y)+stick
	control=control.limit_length()
	if sim.phase in ["ready","charging"]:
		sim.set_aim(sim.aim+Vector3(control.x,0,control.y)*dt*4)
		if keyboard_charge:
			sim.power=clampf((sim.clock-cast_start)/1.15,0.08,1)
		elif sim.phase=="charging" and cast_max<.1 and cast_swing<.1:
			sim.power=clampf((sim.clock-cast_start)/1.15,.08,1)
	elif sim.phase=="fight":
		sim.rod_side=lerpf(sim.rod_side,control.x,minf(dt*8,1))
		sim.rod_lift=lerpf(sim.rod_lift,clampf(0.46-control.y*0.52,.06,.98),minf(dt*5,1))
		sim.reel=maxf(touch_reel,1.0 if space_reel else 0.0)
		touch_reel=move_toward(touch_reel,0,dt*3.5)
	sim.step(dt)
	if sim.phase == "fight":
		if sim.fight_elapsed > .25 and sim.clock - fight_pulse_at > .65:
			if sim.tension > 9.4 or (sim.line_wear > .8 and sim.tension > 5.0):
				if not previous_danger:
					trigger_haptic("danger")
					fight_pulse_at = sim.clock
					previous_danger = true
			elif sim.payout and not previous_payout:
				trigger_haptic("drag")
				fight_pulse_at = sim.clock
			elif sim.fight_mode != previous_fight_move and sim.fight_mode in ["run","side","dive"] and sim.tension > 2.0:
				trigger_haptic("heavy_pull" if sim.fish_weight > 1.0 else "pull")
				fight_pulse_at = sim.clock
		if sim.tension < 8.5 and (sim.line_wear <= .8 or sim.tension < 4.5):
			previous_danger = false
		previous_payout = sim.payout
		previous_fight_move = sim.fight_mode
	else:
		previous_payout = false
		previous_danger = false
		previous_fight_move = ""
		fight_pulse_at = sim.clock
	if sim.phase == "taste":
		for i in range(sim.taste_centers.size()):
			var nibble_time: float = sim.taste_centers[i]
			if i > last_taste_pulse and sim.elapsed >= nibble_time and sim.elapsed-dt < nibble_time:
				last_taste_pulse = i
				if sim.lele_slot < 0 or sim.lele_signal() >= .35:
					trigger_haptic("nibble")
				break
	if sim.phase!=last_phase:
		print("GALATAMA: ",sim.phase)
		if sim.phase == "taste":
			last_taste_pulse = -1
		elif sim.phase == "bite" and sim.lele_slot < 0:
			trigger_haptic("bite")
		if sim.phase in ["landing","result"]:
			clear_input()
		if sim.phase=="settle":
			play_fx(splash_sound)
		elif sim.phase=="fight":
			play_fx(strike_sound)
		last_phase=sim.phase
	if sim.lele_slot >= 0:
		var signal_ready := sim.can_strike()
		if signal_ready and not previous_lele_signal:
			trigger_haptic("bite")
		previous_lele_signal = signal_ready

func _process(dt: float) -> void:
	if warmup_active or paused or book_open:
		return
	# Physics and touch input remain at 60 Hz. Limit dynamic mesh uploads to the
	# stable visual cadence (60 desktop / 30 mobile), including bite/taste phases.
	# A phase transition still renders immediately so cues never wait for a tick.
	visual_elapsed += dt
	if visual_elapsed < 1.0/visual_hz and sim.phase == last_visual_phase:
		return
	var frame_dt := visual_elapsed
	visual_elapsed = fmod(visual_elapsed,1.0/visual_hz)
	update_visuals(frame_dt)

func aim_at(pixel: Vector2) -> void:
	var origin:=camera.project_ray_origin(pixel)
	var direction:=camera.project_ray_normal(pixel)
	if direction.y>=-0.008:
		return
	var distance: float=-origin.y/direction.y
	var p:=origin+direction*distance
	if p.z < -1.8 and p.z > -24:
		sim.set_aim(p)

func clear_input() -> void:
	active.clear()
	stick=Vector2.ZERO
	touch_reel=0
	keyboard_charge=false
	space_reel=false
	sim.reel=0
	if sim.phase=="charging":
		sim.set_phase("ready")
		sim.power=0

func toggle_pause() -> void:
	if book_open:
		book_open=false
		hud.queue_redraw()
		return
	paused=not paused
	clear_input()
	hud.queue_redraw()

func has_mode(mode: String) -> bool:
	for a in active.values():
		if a.mode==mode:
			return true
	return false

func pointer_down(id: int,p: Vector2) -> void:
	var s:=get_viewport().get_visible_rect().size
	var n:=p/s
	var ui:=n*Vector2(1280,720)
	if book_open:
		if Rect2(476,578,328,43).has_point(ui) or Rect2(800,18,152,45).has_point(ui):
			book_open=false
			hud.queue_redraw()
		return
	if n.x>0.93 and n.y<0.11:
		toggle_pause()
		return
	if paused:
		if Rect2(514,302,252,44).has_point(ui):
			haptics_enabled = not haptics_enabled
			hud.queue_redraw()
		elif Rect2(514,365,252,48).has_point(ui):
			toggle_pause()
		elif Rect2(514,427,252,48).has_point(ui):
			clear_input()
			get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
		return
	if sim.phase=="ready" and Rect2(800,18,152,45).has_point(ui):
		clear_input()
		book_open=true
		hud.queue_redraw()
		return
	if sim.phase=="result":
		if Rect2(450,535,380,78).has_point(ui):
			clear_input()
			sim.reset()
		return
	if Rect2(1008,18,111,45).has_point(ui):
		help=not help
		return
	if Rect2(1125,18,65,45).has_point(ui):
		sound_on=not sound_on
		if not sound_on:
			sound_player.stop()
		return
	if sim.phase in ["ready","charging","fight"] and Rect2(980,76,280,46).has_point(ui):
		if ui.x<1028:
			sim.change_drag(-1)
		elif ui.x>1212:
			sim.change_drag(1)
		return
	if sim.lele_slot >= 0 and sim.phase=="ready" and Rect2(980,130,280,71).has_point(ui):
		if ui.x<1038: sim.change_lele_depth(-.10)
		elif ui.x>1202: sim.change_lele_depth(.10)
		hud.queue_redraw()
		return
	if n.x<0.18 and n.y>0.68:
		if has_mode("stick"):
			return
		active[id]={"mode":"stick","start":p}
		stick=(p-Vector2(s.x*0.092,s.y*0.842))/(s.y*0.092)
		stick=stick.limit_length()
	elif n.x>0.73 and n.y>0.62:
		if has_mode("action"):
			return
		if sim.ready_to_net():
			sim.net()
			return
		# A press when the sustained bite begins is accepted immediately.
		# No need to wait for pointer-up, and the same event cannot also reel.
		if sim.phase in ["bite","wait","taste","approach","settle"]:
			var valid_bite := sim.can_strike()
			sim.strike()
			if valid_bite and sim.phase == "fight":
				trigger_haptic("hook")
			hud.queue_redraw()
			return
		active[id]={"mode":"action","start":p,"last":p,"time":sim.clock,"last_time":sim.clock}
		if sim.phase=="ready":
			cast_start=sim.clock
			cast_max=0
			cast_swing=0
			sim.set_phase("charging")
	elif sim.phase in ["ready","charging"] and n.y>0.12 and n.y<0.82 and not (help and n.x<0.26 and n.y<0.28) and not (help and n.x>0.76 and n.y<0.28):
		active[id]={"mode":"aim","start":p}
		aim_at(p)
	
func pointer_move(id: int,p: Vector2) -> void:
	if not active.has(id):
		return
	var a: Dictionary=active[id]
	var s:=get_viewport().get_visible_rect().size
	if a.mode=="stick":
		stick=((p-Vector2(s.x*0.092,s.y*0.842))/(s.y*0.092)).limit_length()
	elif a.mode=="aim":
		aim_at(p)
	elif a.mode=="action":
		var delta: Vector2=p-a.start
		if sim.phase=="charging":
			cast_max=clampf(maxf(cast_max,delta.y/(s.y*.16)),0,1)
			var speed: float=(a.last.y-p.y)/maxf(.016,sim.clock-float(a.last_time))/s.y
			cast_swing=maxf(cast_swing,clampf(speed*.36,0,1))
			sim.power=clampf(maxf(cast_max*.78+cast_swing*.22,(sim.clock-cast_start)/1.9),.08,1)
		elif sim.phase=="fight":
			var prev: Vector2=a.last-Vector2(s.x*0.875,s.y*0.842)
			var curr:=p-Vector2(s.x*0.875,s.y*0.842)
			if prev.length()>10 and curr.length()>10:
				var spin:=prev.angle_to(curr)
				# Positive angular motion is clockwise on screen. A held finger is not winding.
				if spin>0.003 and spin<1.4:
					touch_reel=clampf(touch_reel+spin*2.0,0,1)
		a.last=p
		a.last_time=sim.clock
		active[id]=a

func pointer_up(id: int,p: Vector2) -> void:
	if not active.has(id):
		return
	var a: Dictionary=active[id]
	active.erase(id)
	if a.mode=="stick":
		stick=Vector2.ZERO
	elif a.mode=="action":
		if sim.phase=="charging":
			var duration:=sim.clock-cast_start
			var strength:=clampf(maxf(sim.power,cast_max*.68+cast_swing*.32),.14,1)
			if cast_max<.10 and cast_swing<.10:
				strength=clampf(duration/1.15,.18,1)
			var lateral: float=(p.x-a.start.x)/get_viewport().get_visible_rect().size.x
			sim.set_aim(sim.aim+Vector3(clampf(lateral*4.0,-.75,.75),0,0))
			sim.cast(strength)
		touch_reel=0

func _input(event: InputEvent) -> void:
	if warmup_active:
		return
	if event is InputEventScreenTouch:
		if event.canceled:
			clear_input()
		elif event.pressed:
			pointer_down(event.index,event.position)
		else:
			pointer_up(event.index,event.position)
	elif event is InputEventScreenDrag:
		pointer_move(event.index,event.position)
	elif event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		if event.pressed:
			pointer_down(-1,event.position)
		else:
			pointer_up(-1,event.position)
	elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		pointer_move(-1,event.position)
	elif event is InputEventKey and not event.echo:
		if event.keycode==KEY_ESCAPE and event.pressed:
			toggle_pause()
			return
		if paused or book_open:
			return
		if event.keycode==KEY_H and event.pressed:
			help=not help
		if event.keycode==KEY_SPACE:
			if event.pressed:
				if sim.phase=="ready":
					keyboard_charge=true
					cast_start=sim.clock
					sim.set_phase("charging")
				elif sim.phase in ["wait","taste","bite","approach","settle"]:
					var valid_bite := sim.can_strike()
					sim.strike()
					if valid_bite and sim.phase == "fight":
						trigger_haptic("hook")
				elif sim.phase=="fight":
					space_reel=true
				elif sim.phase=="result":
					clear_input()
					sim.reset()
			else:
				space_reel=false
				if keyboard_charge:
					keyboard_charge=false
					sim.cast(maxf(0.18,sim.power))
		if event.pressed and sim.lele_slot >= 0:
			if event.keycode==KEY_BRACKETLEFT: sim.change_lele_depth(-.10)
			elif event.keycode==KEY_BRACKETRIGHT: sim.change_lele_depth(.10)
		if event.keycode==KEY_E and event.pressed:
			sim.net()
		if event.keycode==KEY_R and event.pressed:
			clear_input()
			sim.reset()
		if event.keycode==KEY_Q and event.pressed:
			sim.change_drag(-1)
		if event.keycode==KEY_F and event.pressed:
			sim.change_drag(1)

func _notification(what: int) -> void:
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and is_instance_valid(hud) and not paused:
		toggle_pause()

func noise_fx(kind: String) -> AudioStreamWAV:
	var wave:=AudioStreamWAV.new()
	wave.format=AudioStreamWAV.FORMAT_16_BITS
	wave.mix_rate=22050
	var duration:=.23 if kind=="splash" else (.082 if kind=="strike" else .028)
	var data:=PackedByteArray()
	var count:=int(wave.mix_rate*duration)
	data.resize(count*2)
	var local_rng:=RandomNumberGenerator.new()
	local_rng.seed=700+count
	var smooth_noise:=0.0
	for i in range(count):
		var sec:=float(i)/wave.mix_rate
		var envelope:=exp(-sec*(20.0 if kind=="splash" else 85.0))*minf(1.0,sec*1800.0)
		var n:=local_rng.randf_range(-1,1)
		smooth_noise=lerpf(smooth_noise,n,.19)
		var val:=smooth_noise*.75
		if kind=="splash":
			val+=sin(TAU*(155.0-65.0*sec)*sec)*.13
		elif kind=="strike":
			val=n*.24+sin(TAU*145.0*sec)*.35
		else:
			val=n*.31+sin(TAU*840.0*sec)*.35
		data.encode_s16(i*2,int(clampf(val*envelope,-1,1)*21000))
	wave.data=data
	return wave

func build_sounds() -> void:
	sound_player=AudioStreamPlayer.new()
	sound_player.volume_db=-15
	add_child(sound_player)
	splash_sound=noise_fx("splash")
	click_sound=noise_fx("click")
	strike_sound=noise_fx("strike")

func trigger_haptic(kind: String) -> void:
	if not haptics_enabled:
		return
	var duration := 16
	if kind == "bite":
		duration = 40
	elif kind == "hook":
		duration = 34
	if kind == "danger":
		duration = 110
	elif kind == "drag":
		duration = 36
	elif kind == "pull":
		duration = 25
	elif kind == "heavy_pull":
		duration = 55
	if OS.has_feature("web"):
		# Browser Vibration API is best effort and may be unavailable or blocked.
		match kind:
			"nibble": JavaScriptBridge.eval("if (navigator.vibrate) navigator.vibrate(14)")
			"bite": JavaScriptBridge.eval("if (navigator.vibrate) navigator.vibrate([28,32,48])")
			"danger": JavaScriptBridge.eval("if (navigator.vibrate) navigator.vibrate([55,35,55])")
			"drag": JavaScriptBridge.eval("if (navigator.vibrate) navigator.vibrate([18,24,18])")
			"pull": JavaScriptBridge.eval("if (navigator.vibrate) navigator.vibrate(25)")
			"heavy_pull": JavaScriptBridge.eval("if (navigator.vibrate) navigator.vibrate(55)")
			_: JavaScriptBridge.eval("if (navigator.vibrate) navigator.vibrate(34)")
	elif OS.has_feature("android"):
		Input.vibrate_handheld(duration, 0.45 if kind == "nibble" else 0.75)

func play_fx(fx: AudioStreamWAV) -> void:
	if not sound_on or not is_instance_valid(sound_player):
		return
	sound_player.stream=fx
	sound_player.play()

func update_sounds(dt: float) -> void:
	sound_tick=maxf(sound_tick-dt,0)
	if sim.phase=="fight" and sound_tick<=0.0:
		if sim.payout:
			play_fx(click_sound)
			sound_tick=lerpf(.16,.047,clampf(sim.payout_rate/2.0,0,1))
		elif sim.reel_rate>.22:
			play_fx(click_sound)
			sound_tick=.17

