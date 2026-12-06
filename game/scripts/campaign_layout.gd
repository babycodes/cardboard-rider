extends RefCounted

const LEVEL_COUNT := 25
const BOSS_MINIS := {"box_king": "mini_king", "sky_queen": "mini_queen"}
const ROSTERS := [
	["sprout", "beetle", "hopper", "kite"],
	["beetle", "hopper", "kite", "shield", "mini_king"],
	["kite", "shield", "mini_king", "dart", "mini_queen"],
]
const DECADE_DEBUTS := ["", "shield", "dart"]
const FLIGHT_OFFSETS := {"kite": 104.0, "mini_queen": 114.0, "dart": 92.0}
const SPAWN := Vector2(220, 640)
const AREAS := ["Halaman Bengkel", "Hutan Lipatan", "Reruntuhan Kardus", "Kepulauan Awan"]
const SKY := ["eccfa1", "adcbb1", "eab789", "a7cade"]
const RIDGE := ["8d9c70", "527984", "a76361", "7c98c2"]
const FOREGROUND := ["ffffff", "94c99f", "ffd3a5", "c4d8ff"]
const SOIL := ["76503b", "514954", "794d44", "565779"]


static func biome(level: int) -> int:
	return clampi(floori((level - 1) / 5.0), 0, AREAS.size() - 1)


static func boss_kind(level: int) -> String:
	if level <= 0 or level > LEVEL_COUNT or level % 10 != 0:
		return ""
	return "box_king" if level % 20 == 10 else "sky_queen"


static func build(level: int) -> Dictionary:
	var field := biome(level)
	var boss := boss_kind(level)
	if not boss.is_empty():
		return {
			"width": 4800.0,
			"ground": [Rect2(0, 640, 4800, 300)],
			"platforms": [Rect2(2490, 530, 240, 32), Rect2(2780, 548, 155, 32), Rect2(3300, 548, 168, 32), Rect2(3516, 524, 240, 32)] if field == 3 else [Rect2(2520, 533, 256, 32), Rect2(3230, 532, 192, 32)],
			"enemies": [
				_enemy("beetle", 1050, 640, 240), _enemy("kite", 1700, 548, 170),
				_enemy(boss, 3080, 500 if field == 3 else 640, 470),
			],
			"checkpoint": Vector2(2320, 640),
			"exit": Vector2(4580, 640),
		}

	var decade := floori((level - 1) / 10.0)
	var roster: Array = ROSTERS[decade]
	var previous_boss := boss_kind(level - 1)
	var mini: String = BOSS_MINIS.get(previous_boss, "")
	var rng := RandomNumberGenerator.new()
	rng.seed = 9647 + level * 9091
	var ground: Array[Rect2] = []
	var platforms: Array[Rect2] = []
	var enemies: Array[Dictionary] = []
	var x := 0.0
	var route_sections := 5 + field
	var checkpoint := SPAWN
	for section in route_sections:
		var width := float(rng.randi_range(13, 18) * 64)
		var top := 640.0 if section in [0, route_sections - 1] else 640.0 - rng.randi_range(0, field + 1) * 16.0
		ground.append(Rect2(x, top, width, 940 - top))
		var platform_y := top - rng.randi_range(6, 7) * 16.0
		var platform_x := x + rng.randi_range(3, 5) * 64.0
		platforms.append(Rect2(platform_x, platform_y, 192 + (section % 3) * 48, 32))
		if field >= 2:
			platforms.append(Rect2(platform_x + 235, platform_y - 90, 190, 32))
		if section > 0 and section < route_sections - 1:
			var kind: String = roster[(section + level) % roster.size()]
			if not mini.is_empty():
				if section == 1:
					kind = mini
				elif section == 2:
					kind = DECADE_DEBUTS[decade]
			enemies.append(_enemy(kind, x + width * 0.61, top - float(FLIGHT_OFFSETS.get(kind, 0.0)), 142))
			if field >= 2 and section % 2 == 1:
				enemies.append(_enemy("kite", platform_x + 360, platform_y - 83, 118))
		if section == floori(route_sections / 2.0):
			checkpoint = Vector2(x + 124, top)
		x += width
		if section < route_sections - 1:
			x += rng.randi_range(65, 105)
	return {"width": x, "ground": ground, "platforms": platforms, "enemies": enemies,
		"checkpoint": checkpoint, "exit": Vector2(x - 210, 640)}


static func _enemy(kind: String, x: float, y: float, roam: float) -> Dictionary:
	return {"kind": kind, "position": Vector2(x, y), "roam": roam}
