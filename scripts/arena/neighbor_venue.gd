extends Node3D
## Regular competition banks around the training pond. All scenery is static.
## Fifteen slots each bank; only 07 and 09 are occupied by NPCs for this review.
const SPACING := 2.0
const PLAYER_SLOT := 7
const NEAR_EDGE := .55
const FAR_EDGE := -23.45
const FLOOR_Y := .21
const BOT_LAYER := 2
const SHORE = preload("res://assets/shore.png")
const FONT = preload("res://assets/Inter-Bold.ttf")
var batches: Dictionary = {}
var marks: Array[Label3D] = []

static func slot_center(slot: int) -> Vector3:
	return Vector3((float(slot%15)-7.)*SPACING,FLOOR_Y,1.52 if slot<15 else -24.42)

func shape(p: Vector3, size: Vector3, color: Color, rotation := Vector3.ZERO) -> void:
	if not batches.has(color):
		batches[color] = []
	batches[color].append(Transform3D(Basis.from_euler(rotation).scaled_local(size),p))

func _ready() -> void:
	# Ground and actual concrete edges eliminate the floating photo-plane gaps.
	var concrete := Color("#777b6f")
	var slab := Color("#a7a59a")
	var slab2 := Color("#999a90")
	var cope := Color("#c1baaa")
	var steel := Color("#45544d")
	var roof := Color("#586b63")
	shape(Vector3(0,-2.2,-11.45),Vector3(76,.5,62),Color("#626f50"))
	for bank in 2:
		var sign_z := 1. if bank==0 else -1.
		var edge := NEAR_EDGE if bank==0 else FAR_EDGE
		var z := edge+sign_z*1.48
		shape(Vector3(0,-.45,z),Vector3(30.4,1.30,2.96),concrete)
		shape(Vector3(0,.11,edge+sign_z*.10),Vector3(30.4,.20,.20),cope)
		shape(Vector3(0,.04,edge+sign_z*3.02),Vector3(30.4,.34,.12),steel)
		shape(Vector3(0,-.08,edge+sign_z*6.6),Vector3(33,.45,7.),Color("#84856c"))
		for i in 15:
			var index := bank*15+i
			var center := slot_center(index)
			shape(Vector3(center.x,.155,z),Vector3(1.975,.11,2.90),slab if i%2==0 else slab2)
			shape(Vector3(center.x+1.,.218,z),Vector3(.034,.012,2.9),cope)
			var pl := Vector3(center.x,.335,edge+sign_z*.34)
			shape(pl,Vector3(.44,.24,.09),Color("#b99554") if index==PLAYER_SLOT else Color("#314d42"))
			var label := Label3D.new()
			label.name = "Lapak%02d"%(index+1)
			label.text = "%02d"%(index+1)
			label.font = FONT
			label.font_size = 42
			label.pixel_size = .004
			label.modulate = Color("#fff3cd")
			label.outline_size = 2
			label.position = pl+Vector3(0,0,.051)
			label.rotation.y = 0.
			add_child(label)
			marks.append(label)
			# No dummy people. Empty lapaks are genuinely unoccupied.
		# Open-sided shelter; columns on the BACK edge, no obstruction between neighbours.
		for i in 5:
			var x := (i-2)*6.
			shape(Vector3(x,3.04,edge+sign_z*2.24),Vector3(6.03,.12,2.7),roof,Vector3(sign_z*.085,0,0))
			shape(Vector3(x,2.91,edge+sign_z*.94),Vector3(6.,.10,.12),steel)
			shape(Vector3(x,2.88,edge+sign_z*3.47),Vector3(6.,.15,.16),steel)
		for i in 6:
			shape(Vector3((i-2.5)*6.,1.61,edge+sign_z*2.72),Vector3(.12,2.86,.12),steel)
		for i in 61:
			shape(Vector3((i-30)*.5,3.107,edge+sign_z*2.24),Vector3(.035,.045,2.7),steel,Vector3(sign_z*.085,0,0))
	# Side coping bounds the exact original 30 x 24 pond. Walkways continue behind stalls.
	for side in [-1.,1.]:
		shape(Vector3(side*15.40,-.42,-11.45),Vector3(.80,1.26,24.0),concrete)
		shape(Vector3(side*15.06,.21,-11.45),Vector3(.18,.12,24.0),cope)
		shape(Vector3(side*18.45,-.06,-11.45),Vector3(5.3,.54,30.0),Color("#888e75"))
		# Wide photographic side screens use the original master-style bank image.
		var wall := MeshInstance3D.new()
		var quad := QuadMesh.new()
		quad.size = Vector2(58.,19.9)
		wall.mesh = quad
		wall.rotation.y = -side*PI/2.
		wall.position = Vector3(side*23.,9.92,-11.45)
		var sm := ShaderMaterial.new()
		sm.shader = preload("res://shaders/bank.gdshader")
		sm.set_shader_parameter("shore",SHORE)
		wall.material_override = sm
		wall.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(wall)
	flush()

func flush() -> void:
	var unit := BoxMesh.new()
	for color in batches:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = unit
		mm.instance_count = batches[color].size()
		for i in mm.instance_count:
			mm.set_instance_transform(i,batches[color][i])
		var mat := StandardMaterial3D.new()
		mat.albedo_color = color
		mat.roughness = .92
		var inst := MultiMeshInstance3D.new()
		inst.multimesh = mm
		inst.material_override = mat
		inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(inst)
