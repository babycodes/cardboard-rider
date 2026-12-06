extends SceneTree

const Layout := preload("res://scripts/campaign_layout.gd")

var game: Node
var failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	game = root.get_node("Game")
	game.save_path = "user://campaign_smoke_%d.json" % OS.get_process_id()
	game.collected_shards.assign(game.Suit.PART_IDS.keys())
	game.suit_ready = true
	game.campaign_finished = false
	game.level_number = 1
	game.checkpoint_pos = Layout.SPAWN
	change_scene_to_file("res://scenes/main.tscn")
	await scene_changed
	await _frames(4)
	var distinct_kinds := {}
	var unique_layouts := {}

	for level in range(1, Layout.LEVEL_COUNT + 1):
		var map := current_scene
		var player := map.get_node("Player") as CharacterBody2D
		_check("loaded level %d" % level, game.level_number == level and player.global_position.distance_to(Layout.SPAWN) < 4.0)
		if level == 1:
			await _feet()
		if level > 1:
			var layout := Layout.build(level)
			unique_layouts[str(layout.ground) + str(layout.platforms)] = true
			_check("expanded stage %d" % level, map.world_right > 3800.0)
			if level == 2:
				await _cross_gap(player, layout.ground[0], layout.ground[1])
			for enemy in get_nodes_in_group("enemy"):
				distinct_kinds[enemy.kind] = true
			for i in range(1, layout.ground.size()):
				var previous: Rect2 = layout.ground[i - 1]
				var current: Rect2 = layout.ground[i]
				_check("jump route %d.%d" % [level, i], current.position.x - previous.end.x <= 105.0 and absf(previous.position.y - current.position.y) <= 64.0)
		if level % 10 == 0:
			await _challenge(map, player, level)
		else:
			_check("no boss in level %d" % level, not is_instance_valid(map.boss))

		player.global_position = map.get_node("Exit").global_position
		player.velocity = Vector2.ZERO
		await _frames(5)
		_check("exit clears level %d" % level, game.level_finished)
		if level < Layout.LEVEL_COUNT:
			var next := InputEventAction.new()
			next.action = &"interact"
			next.pressed = true
			game._unhandled_input(next)
			if not game.transitioning:
				_check("continue input", false)
				break
			await scene_changed
			await _frames(4)

	_check("layout variation", unique_layouts.size() == Layout.LEVEL_COUNT - 1)
	_check("enemy roster", distinct_kinds.size() == 6)
	_check("campaign complete", game.campaign_finished and not game.advance_level())
	game.campaign_finished = false
	game.level_number = 1
	game.suit_ready = false
	game.load_game()
	_check("save restores completed campaign", game.level_number == 20 and game.suit_ready and game.campaign_finished)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path))
	await create_timer(.45).timeout
	print("CAMPAIGN TEST SUMMARY failures=%d" % failures)
	quit(1 if failures > 0 else 0)


func _cross_gap(player: CharacterBody2D, takeoff: Rect2, landing: Rect2) -> void:
	player.global_position = Vector2(takeoff.end.x - 44.0, takeoff.position.y - 1.0)
	await _frames(6)
	Input.action_press("move_right")
	await _frames(5)
	Input.action_press("jump")
	await _frames(50)
	Input.action_release("move_right")
	Input.action_release("jump")
	await _frames(4)
	_check("player jumps and lands across a campaign gap",
		player.global_position.x > landing.position.x and player.is_on_floor() and absf(player.global_position.y - landing.position.y) < 2.0)


func _challenge(map: Node, player: CharacterBody2D, level: int) -> void:
	player.global_position = map.get_node("Exit").global_position
	await _frames(5)
	_check("boss %d locks exit" % level, not game.level_finished)
	var boss: CharacterBody2D = map.boss
	_check("boss %d arena and identity" % level, boss.kind == Layout.boss_kind(level) and boss.airborne == (level == 20))
	player.global_position = boss.global_position - Vector2(230, 0)
	boss.attack_time = 0.02
	await _frames(64)
	var shots := get_nodes_in_group("boss_hazard")
	_check("boss %d launches telegraphed hazards" % level, not shots.is_empty())
	if not shots.is_empty():
		var shot: Node2D = shots.back()
		var origin := shot.global_position
		await _frames(4)
		_check("boss %d hazard travels or hits a surface" % level, not is_instance_valid(shot) or shot.global_position.distance_to(origin) > 15.0)
	boss.pause = 3.0
	player.global_position = boss.global_position + Vector2(-145, 50.0 - boss.size.y * .5)
	player.velocity = Vector2.ZERO
	player.hurt_timer = 0.0
	player.power_cooldown = 0.0
	player.facing = 1
	game.element = game.Suit.FIRE
	var before: int = boss.health
	_check("cast at boss %d" % level, player.try_power())
	await _frames(18)
	_check("real projectile hits boss %d" % level, boss.health == before - 1)
	while boss.health > 0:
		boss.invulnerability = 0.0
		boss.take_element_hit(game.Suit.FIRE)
	await _frames(3)
	_check("defeated boss %d opens exit" % level, map.exit_lock_reason().is_empty())


func _feet() -> void:
	var player := current_scene.get_node("Player") as CharacterBody2D
	var sprite := player.get_node("Sprite")
	await _frames(5)
	_check("idle sole against physical ground", absf(player.global_position.y + sprite.visual_sole_y - 640.0) < 1.2)
	Input.action_press("move_right")
	for i in 16:
		await _frames(1)
		_check("running sole contact %d" % i, sprite.planted and absf(player.global_position.y + sprite.visual_sole_y - 640.0) < 1.2)
	Input.action_release("move_right")
	Input.action_press("jump")
	await _frames(5)
	Input.action_release("jump")
	_check("sole is released in the air", not sprite.planted and player.global_position.y < 620.0)


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(label: String, passed: bool) -> void:
	if not passed:
		failures += 1
	print("CAMPAIGN %s %s" % ["PASS" if passed else "FAIL", label])
