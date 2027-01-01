extends Node3D
## Preview actor with deterministic animation poses; never changes simulation state.
const Factory = preload("res://scripts/assets/fish_species_factory.gd")
const MODES := ["Diam", "Berenang", "Menyambar", "Meronta", "Diangkat"]
const SIZES := [0.75, 1.0, 1.30]
var species: String = "Nila"
var model: MeshInstance3D
var mode: int = 1
var size_index: int = 1
var elapsed: float = 0.0

func configure(new_species: String) -> void:
	if is_instance_valid(model):
		remove_child(model)
		model.queue_free()
	species = new_species
	model = Factory.create(species)
	add_child(model)
	set_size(size_index)
	pose_at(0.0)

func set_size(index: int) -> void:
	size_index = clampi(index,0,2)
	scale = Vector3.ONE*SIZES[size_index]

func set_mode(index: int) -> void:
	mode = clampi(index,0,MODES.size()-1)
	elapsed = 0.0
	pose_at(0.0)

func _process(delta: float) -> void:
	elapsed += delta
	pose_at(elapsed)

func pose_at(t: float) -> void:
	if not is_instance_valid(model):
		return
	var speed := 1.0 if species == "Nila" else (0.78 if species == "Lele" else 1.18)
	var phase := t*TAU*1.35*speed
	var amplitude := 0.055
	var jaw := 0.0
	position = Vector3.ZERO
	rotation = Vector3.ZERO
	match mode:
		0:
			amplitude = 0.008
			phase = t*TAU*0.5
		1:
			position = Vector3(sin(t*1.1)*0.13,sin(t*1.7)*0.024,0)
			rotation.y = sin(t*1.1)*0.11
		2:
			var progress := fmod(t,2.6)/2.6
			var burst := exp(-pow((progress-0.48)*10.0,2.0))
			amplitude = 0.025+burst*0.14
			jaw = burst*0.035
			phase = t*TAU*2.7*speed
			position = Vector3(burst*0.30,-burst*0.07,0)
			rotation.z = -burst*0.25
		3:
			amplitude = 0.16+sin(t*2.1)*0.045
			phase = t*TAU*3.6*speed
			rotation.x = sin(t*5.2)*0.39
			rotation.y = sin(t*4.8)*0.26
			position = Vector3(sin(t*3.1)*0.11,sin(t*4.6)*0.065,0)
		4:
			amplitude = 0.10*(0.6+0.4*sin(t*2.0))
			phase = t*TAU*2.8*speed
			rotation.z = 1.04+sin(t*2.8)*0.13
			position.y = 0.10+sin(t*1.4)*0.03
	var material := model.material_override as ShaderMaterial
	material.set_shader_parameter("phase",phase)
	material.set_shader_parameter("amplitude",amplitude)
	material.set_shader_parameter("jaw_open",jaw)
