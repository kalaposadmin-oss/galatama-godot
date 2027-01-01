extends RefCounted
## Preview-only NPC behaviour. No FishingSim, collisions, navigation or physics.
enum Activity { BAIT, CAST, WAIT, STRIKE, FIGHT, LAND, RESET }
const LABELS := ["Meracik umpan", "Lempar", "Menunggu", "Sentak", "Melawan ikan", "Angkat ikan", "Menyiapkan ulang"]
const LAPAK_COUNT := 30
const PLAYER_SLOT := 7
var rng := RandomNumberGenerator.new()
var bots: Array[Dictionary] = []
var events: Array[Dictionary] = []
var clock := 0.0

func _init(seed_value: int = 20270101) -> void:
	rng.seed = seed_value
	for slot in range(LAPAK_COUNT):
		if slot == PLAYER_SLOT:
			continue
		var style := slot % 4
		var state := Activity.WAIT if slot % 3 != 0 else Activity.BAIT
		var span := rng.randf_range(1.0, 7.0)
		bots.append({"slot": slot, "style": style, "state": state, "elapsed": 0.0,
			"duration": span, "total": 0, "weight": 0.0, "caught": false, "phase": rng.randf()*TAU})

func step(dt: float) -> void:
	if dt <= 0.0:
		return
	clock += dt
	for bot in bots:
		bot.elapsed += dt
		while bot.elapsed >= bot.duration:
			bot.elapsed -= bot.duration
			advance(bot)

func advance(bot: Dictionary) -> void:
	match bot.state:
		Activity.BAIT:
			bot.state = Activity.CAST
			bot.duration = rng.randf_range(0.9, 1.6)
		Activity.CAST:
			bot.state = Activity.WAIT
			bot.duration = rng.randf_range(5.0, 25.0) * [1.0, 1.3, 0.85, 0.9][bot.style]
		Activity.WAIT:
			bot.state = Activity.STRIKE
			bot.duration = 0.6
		Activity.STRIKE:
			if rng.randf() < [0.43, 0.65, 0.57, 0.78][bot.style]:
				bot.state = Activity.FIGHT
				bot.weight = rng.randf_range(0.28, 2.6) if rng.randf() < 0.93 else rng.randf_range(2.7, 4.8)
				bot.duration = rng.randf_range(3.5, 7.0) + bot.weight * 2.3
			else:
				bot.state = Activity.RESET
				bot.duration = rng.randf_range(1.5, 3.0)
		Activity.FIGHT:
			bot.caught = rng.randf() < [0.60, 0.78, 0.69, 0.88][bot.style] - bot.weight * 0.055
			bot.state = Activity.LAND if bot.caught else Activity.RESET
			bot.duration = 2.8 if bot.caught else 2.0
			if bot.caught:
				bot.total += 1
				events.append({"slot":bot.slot, "weight":bot.weight, "caught":true})
			else:
				events.append({"slot":bot.slot, "weight":bot.weight, "caught":false})
		Activity.LAND:
			bot.state = Activity.RESET
			bot.duration = 2.5
		Activity.RESET:
			bot.state = Activity.BAIT
			bot.duration = rng.randf_range(2.0, 4.8)
			bot.caught = false
			bot.weight = 0.0

static func slot_position(slot: int) -> Vector3:
	return Vector3((float(slot % 15)-7.0)*2.35, 0.0, 10.0 if slot < 15 else -10.0)

static func facing(slot: int) -> float:
	return -1.0 if slot < 15 else 1.0
