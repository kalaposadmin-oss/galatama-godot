extends RefCounted
## Five ordered school encounters. Values are game tuning, not biological claims.
## Bite patterns are weighted per encounter so individual Nila retain their character.
## Free practice never uses this table.
const SLOTS := [
	{"name":"Nila pemula", "skill":"Baca tarikan yang menetap", "base_id":0, "weight":Vector2(.40,.60), "power":.75, "endurance":.72, "taste":[.65,1.1], "nips":1, "false_cycles":0, "window":Vector2(2.5,3.2), "run":[.65,1.15], "rest":[1.7,2.5], "moves":["run","toward","recover"], "first_move":"run", "dip":1.12, "nip_scale":.8},
	{"name":"Nila pencicip", "skill":"Sabar membaca kedutan kecil", "base_id":0, "weight":Vector2(.55,.80), "power":.87, "endurance":.86, "taste":[2.6,3.7], "nips":5, "false_cycles":1, "window":Vector2(1.55,2.05), "run":[.9,1.55], "rest":[1.4,2.2], "moves":["run","toward","side","recover"], "first_move":"run", "dip":.63, "nip_scale":.70},
	{"name":"Nila berat", "skill":"Kendalikan drag dan senar", "base_id":3, "weight":Vector2(1.35,1.65), "power":1.32, "endurance":1.12, "taste":[.8,1.5], "nips":1, "false_cycles":0, "window":Vector2(1.3,1.85), "run":[1.8,2.7], "rest":[1.2,1.9], "moves":["dive","run","dive","side","toward"], "first_move":"dive", "dip":1.20, "nip_scale":1.12},
	{"name":"Nila gesit", "skill":"Ikuti arah lari ikan", "base_id":2, "weight":Vector2(.72,.98), "power":1.09, "endurance":.94, "taste":[1.2,1.8], "nips":2, "false_cycles":0, "window":Vector2(.95,1.35), "run":[.7,1.4], "rest":[.8,1.45], "moves":["side","side","toward","run","side","dive"], "first_move":"side", "dip":.87, "nip_scale":.85},
	{"name":"Nila licik", "skill":"Gabungkan timing, arah dan drag", "base_id":3, "weight":Vector2(.95,1.25), "power":1.16, "endurance":1.02, "taste":[2.1,3.1], "nips":4, "false_cycles":1, "window":Vector2(.90,1.30), "run":[1.0,2.0], "rest":[.9,1.75], "moves":["run","dive","side","toward","side","run"], "first_move":"side", "dip":.84, "nip_scale":1.0}
]

## centers are normalized over the selected fish's taste duration. The small
## timing/amplitude changes are intentionally bounded; the fish profile still
## owns bite timing window, weight, stamina and fight strength.
const PATTERNS := [
	{"id":"pencicip_beruntun", "name":"Kedutan beruntun", "affinity":[1.3,1.8,.2,.7,1.2], "centers":[.12,.27,.61,.79], "strengths":[.70,.46,1.05,.62], "slide":.025, "lift":0.0, "false_cycles":0, "bite_depth":.94, "bite_speed":.90, "bite_lift":0.0, "bite_lift_time":0.0, "side_pull":.48, "opening":"run"},
	{"id":"ragu_berjeda", "name":"Kedutan lalu jeda", "affinity":[1.0,1.5,.25,.8,1.3], "centers":[.18,.72], "strengths":[.66,.92], "slide":.018, "lift":.0, "false_cycles":0, "bite_depth":.96, "bite_speed":.88, "bite_lift":.045, "bite_lift_time":.18, "side_pull":.42, "opening":"toward"},
	{"id":"tipuan_kembali", "name":"Tipuan lalu kembali", "affinity":[.4,1.2,.35,.7,1.8], "centers":[.34], "strengths":[.72], "slide":.018, "lift":0.0, "false_cycles":1, "bite_depth":.96, "bite_speed":.90, "bite_lift":0.0, "bite_lift_time":0.0, "side_pull":.48, "opening":"run"},
	{"id":"angkat_lalu_turun", "name":"Kambangan terangkat lalu turun", "affinity":[.6,1.0,.5,.8,1.4], "centers":[.19,.48,.76], "strengths":[.65,.48,.96], "slide":.022, "lift":.060, "false_cycles":0, "bite_depth":.92, "bite_speed":.88, "bite_lift":.14, "bite_lift_time":.30, "side_pull":.52, "opening":"side"},
	{"id":"turun_perlahan", "name":"Tarikan turun perlahan", "affinity":[.9,.6,1.4,.2,.8], "centers":[.52], "strengths":[.88], "slide":.010, "lift":0.0, "false_cycles":0, "bite_depth":1.08, "bite_speed":.80, "bite_lift":0.0, "bite_lift_time":0.0, "side_pull":.34, "opening":"dive"},
	{"id":"geser_samping", "name":"Kambangan bergeser", "affinity":[.3,1.0,.2,1.8,1.4], "centers":[.24,.66], "strengths":[.70,.90], "slide":.065, "lift":0.0, "false_cycles":0, "bite_depth":.96, "bite_speed":1.08, "bite_lift":0.0, "bite_lift_time":0.0, "side_pull":.92, "opening":"side"},
	{"id":"sentuh_cepat", "name":"Sentuhan cepat", "affinity":[1.2,.5,.25,1.5,.8], "centers":[.39], "strengths":[1.12], "slide":.028, "lift":.012, "false_cycles":0, "bite_depth":.90, "bite_speed":1.13, "bite_lift":.025, "bite_lift_time":.14, "side_pull":.66, "opening":"run"},
	{"id":"tarik_dalam", "name":"Tarikan dalam", "affinity":[.2,.3,2.0,.3,.9], "centers":[.55], "strengths":[1.05], "slide":.012, "lift":0.0, "false_cycles":0, "bite_depth":1.12, "bite_speed":.86, "bite_lift":0.0, "bite_lift_time":0.0, "side_pull":.34, "opening":"dive"},
	{"id":"dua_kedut_lari", "name":"Dua kedutan lalu lari", "affinity":[.3,1.3,.25,1.8,1.5], "centers":[.16,.34], "strengths":[.67,.98], "slide":.052, "lift":0.0, "false_cycles":0, "bite_depth":1.0, "bite_speed":1.12, "bite_lift":.025, "bite_lift_time":.14, "side_pull":1.0, "opening":"side"},
	{"id":"diam_lalu_sambar", "name":"Diam lalu menyambar", "affinity":[1.0,.9,1.0,.6,1.6], "centers":[.80], "strengths":[1.10], "slide":.040, "lift":.018, "false_cycles":0, "bite_depth":1.03, "bite_speed":1.0, "bite_lift":.070, "bite_lift_time":.20, "side_pull":.62, "opening":"toward"}
]

static func slot(index: int) -> Dictionary:
	var result: Dictionary = SLOTS[clampi(index,0,SLOTS.size()-1)].duplicate(true)
	result["slot_index"] = clampi(index,0,SLOTS.size()-1)
	return result

static func choose_pattern(index: int, random: RandomNumberGenerator, recent_ids: Array[String] = []) -> Dictionary:
	var slot_index := clampi(index,0,SLOTS.size()-1)
	var candidates: Array[Dictionary] = []
	var total_weight := 0.0
	for pattern in PATTERNS:
		var weight := float(pattern.affinity[slot_index])
		if weight > 0.0 and not recent_ids.has(String(pattern.id)):
			candidates.append(pattern)
			total_weight += weight
	# Keep repetition out even if a future data edit leaves too few eligible patterns.
	if candidates.is_empty() and not recent_ids.is_empty():
		var previous := String(recent_ids.back())
		for pattern in PATTERNS:
			var weight := float(pattern.affinity[slot_index])
			if weight > 0.0 and String(pattern.id) != previous:
				candidates.append(pattern)
				total_weight += weight
	if candidates.is_empty():
		return PATTERNS[0].duplicate(true)
	var roll := random.randf() * total_weight
	for pattern in candidates:
		roll -= float(pattern.affinity[slot_index])
		if roll <= 0.0:
			return pattern.duplicate(true)
	return candidates.back().duplicate(true)
