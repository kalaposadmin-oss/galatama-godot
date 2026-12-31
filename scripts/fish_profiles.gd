extends RefCounted

# Gameplay coefficients, not measured biological constants.
# A shuffled bag introduces each profile before repeating, without fixing weight.
const DATA := [
	{"name":"Pencicip", "taste":[1.8,3.1], "nips":3, "bite":4.9, "power":0.91, "endurance":0.88, "run":[0.8,1.6], "rest":[1.5,2.8], "moves":["run","recover","side","recover","toward","run","dive"]},
	{"name":"Penarik pelan", "taste":[1.0,2.0], "nips":1, "bite":5.0, "power":1.01, "endurance":1.08, "run":[1.8,2.6], "rest":[1.2,2.1], "moves":["dive","recover","run","recover","side","recover"]},
	{"name":"Pelari samping", "taste":[0.9,2.1], "nips":2, "bite":4.6, "power":1.05, "endurance":0.98, "run":[1.2,2.3], "rest":[1.0,2.0], "moves":["side","recover","side","toward","run","recover","dive"]},
	{"name":"Penyembur kuat", "taste":[0.6,1.5], "nips":1, "bite":4.5, "power":1.17, "endurance":1.13, "run":[1.2,2.5], "rest":[1.0,2.1], "moves":["run","recover","dive","recover","run","side","toward"]},
]
