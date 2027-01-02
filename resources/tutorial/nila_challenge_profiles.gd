extends RefCounted
## Five ordered school encounters. Values are game tuning, not biological claims.
## Random variation is bounded inside each encounter. Free practice never uses this table.
const SLOTS := [
	{"name":"Nila pemula", "skill":"Baca tarikan yang menetap", "base_id":0, "weight":Vector2(.40,.60), "power":.75, "endurance":.72, "taste":[.65,1.1], "nips":1, "false_cycles":0, "window":Vector2(2.5,3.2), "run":[.65,1.15], "rest":[1.7,2.5], "moves":["run","toward","recover"], "first_move":"run", "dip":1.12, "nip_scale":.8},
	{"name":"Nila pencicip", "skill":"Sabar membaca kedutan kecil", "base_id":0, "weight":Vector2(.55,.80), "power":.87, "endurance":.86, "taste":[2.6,3.7], "nips":5, "false_cycles":1, "window":Vector2(1.55,2.05), "run":[.9,1.55], "rest":[1.4,2.2], "moves":["run","toward","side","recover"], "first_move":"run", "dip":.63, "nip_scale":.70},
	{"name":"Nila berat", "skill":"Kendalikan drag dan senar", "base_id":3, "weight":Vector2(1.35,1.65), "power":1.32, "endurance":1.12, "taste":[.8,1.5], "nips":1, "false_cycles":0, "window":Vector2(1.3,1.85), "run":[1.8,2.7], "rest":[1.2,1.9], "moves":["dive","run","dive","side","toward"], "first_move":"dive", "dip":1.20, "nip_scale":1.12},
	{"name":"Nila gesit", "skill":"Ikuti arah lari ikan", "base_id":2, "weight":Vector2(.72,.98), "power":1.09, "endurance":.94, "taste":[1.2,1.8], "nips":2, "false_cycles":0, "window":Vector2(.95,1.35), "run":[.7,1.4], "rest":[.8,1.45], "moves":["side","side","toward","run","side","dive"], "first_move":"side", "dip":.87, "nip_scale":.85},
	{"name":"Nila licik", "skill":"Gabungkan timing, arah dan drag", "base_id":3, "weight":Vector2(.95,1.25), "power":1.16, "endurance":1.02, "taste":[2.1,3.1], "nips":4, "false_cycles":1, "window":Vector2(.90,1.30), "run":[1.0,2.0], "rest":[.9,1.75], "moves":["run","dive","side","toward","side","run"], "first_move":"side", "dip":.84, "nip_scale":1.0}
]

static func slot(index: int) -> Dictionary:
	return SLOTS[clampi(index,0,SLOTS.size()-1)].duplicate(true)
