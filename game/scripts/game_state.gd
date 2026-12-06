extends Node
const Campaign := preload("res://scripts/campaign_layout.gd")
const Suit := preload("res://scripts/cardboard_suit.gd")

signal shards_changed(total: int)
signal suit_changed
signal hearts_changed(hearts: int)
signal message_requested(text: String)
signal checkpoint_activated(position: Vector2)
signal respawn_requested
signal confirm_requested(text: String)
signal confirm_cleared

const SAVE_PATH := "user://save_kardus.json"
const LAYOUT_VERSION := 2
const CONFIRM_WINDOW_MS := 2500
var shards := 0
var collected_shards: Array[String] = []
var suit_ready := false
var element := Suit.FIRE
var hearts := 3
var max_hearts := 3
var checkpoint_pos := Vector2(220, 640)
var level_finished := false
var level_number := 1
var campaign_finished := false
var transitioning := false
var preview_run := false
var spawn_pos := Vector2(220, 640)
var save_path := SAVE_PATH
var pending_confirm := ""
var confirm_until := 0


func _ready() -> void:
	_register_inputs()
	if OS.get_environment("KARDUS_TEST") == "1":
		save_path = "user://cardboard_rider_smoke_%d.json" % OS.get_process_id()
	var preview := OS.get_environment("KARDUS_PREVIEW_LEVEL")
	if preview.is_valid_int() and OS.get_environment("KARDUS_TEST") != "1":
		preview_run = true
		level_number = clampi(int(preview), 1, Campaign.LEVEL_COUNT)
		if level_number > 1:
			collected_shards.assign(Suit.PART_IDS.keys())
			shards = collected_shards.size()
			suit_ready = true
		return
	load_game()


func _register_inputs() -> void:
	_add_action("move_left", [KEY_A, KEY_LEFT])
	_add_action("move_right", [KEY_D, KEY_RIGHT])
	_add_action("move_up", [KEY_W, KEY_UP])
	_add_action("move_down", [KEY_S, KEY_DOWN])
	_add_action("jump", [KEY_SPACE, KEY_Z])
	_add_action("interact", [KEY_E, KEY_ENTER])
	_add_action("element_power", [KEY_J])
	_add_action("cycle_element", [KEY_U])
	_add_action("respawn", [KEY_R])
	_add_action("restart_run", [KEY_F2])
	_add_action("toggle_fullscreen", [KEY_F11])


func _add_action(action: StringName, keys: Array) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	for keycode in keys:
		var event := InputEventKey.new()
		event.physical_keycode = keycode
		InputMap.action_add_event(action, event)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and not event.is_echo() and level_finished:
		advance_level()
	if event.is_action_pressed("toggle_fullscreen"):
		var mode := DisplayServer.window_get_mode()
		if mode == DisplayServer.WINDOW_MODE_FULLSCREEN:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		else:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	if event.is_action_pressed("respawn"):
		_request_confirm("respawn")
	if event.is_action_pressed("restart_run"):
		_request_confirm("restart")


func _request_confirm(action: String) -> void:
	if pending_confirm == action and Time.get_ticks_msec() <= confirm_until:
		pending_confirm = ""
		confirm_cleared.emit()
		if action == "respawn":
			message_requested.emit("Kembali ke checkpoint")
			respawn_requested.emit()
		else:
			restart_run()
		return
	pending_confirm = action
	confirm_until = Time.get_ticks_msec() + CONFIRM_WINDOW_MS
	if action == "respawn":
		confirm_requested.emit("Tekan R sekali lagi untuk respawn ke checkpoint")
	else:
		confirm_requested.emit("Tekan F2 sekali lagi untuk mulai ulang (progres dihapus)")


func _process(_delta: float) -> void:
	if pending_confirm != "" and Time.get_ticks_msec() > confirm_until:
		pending_confirm = ""
		confirm_cleared.emit()


# ---------------------------------------------------------------------------
# Progression
# ---------------------------------------------------------------------------
func collect_shard(id: String) -> bool:
	if collected_shards.has(id):
		return false
	collected_shards.append(id)
	shards += 1
	shards_changed.emit(shards)
	suit_changed.emit()
	message_requested.emit("%s ditemukan" % Suit.PART_NAMES[Suit.PART_IDS[id]] if Suit.PART_IDS.has(id) else "Serpihan kardus ditemukan")
	save_game()
	return true


func is_shard_collected(id: String) -> bool:
	return collected_shards.has(id)


func part_mask() -> int:
	return Suit.mask(collected_shards)


func part_count() -> int:
	var count := 0
	for slot in Suit.PART_NAMES.size():
		if part_mask() & (1 << slot):
			count += 1
	return count


func assemble_suit() -> bool:
	if suit_ready or part_mask() != Suit.FULL:
		return false
	suit_ready = true
	suit_changed.emit()
	message_requested.emit("Kostum lengkap! J untuk jurus, U untuk ganti elemen")
	save_game()
	return true


func cycle_element() -> void:
	if not suit_ready:
		return
	element = (element + 1) % Suit.ELEMENT_NAMES.size()
	suit_changed.emit()
	message_requested.emit("Jurus %s aktif" % Suit.ELEMENT_NAMES[element])
	save_game()


# ---------------------------------------------------------------------------
# Health / checkpoint
# ---------------------------------------------------------------------------
func damage_player(amount := 1) -> int:
	hearts = maxi(0, hearts - amount)
	hearts_changed.emit(hearts)
	return hearts


func reset_hearts() -> void:
	hearts = max_hearts
	hearts_changed.emit(hearts)


func activate_checkpoint(pos: Vector2) -> void:
	if checkpoint_pos.distance_to(pos) < 4.0:
		return
	checkpoint_pos = pos
	checkpoint_activated.emit(pos)
	message_requested.emit("Checkpoint aktif")
	save_game()


func finish_level() -> void:
	if level_finished:
		return
	level_finished = true
	if level_number == Campaign.LEVEL_COUNT:
		campaign_finished = true
		save_game()


func advance_level() -> bool:
	if transitioning or not level_finished or campaign_finished or level_number >= Campaign.LEVEL_COUNT:
		return false
	transitioning = true
	level_number += 1
	pending_confirm = ""
	checkpoint_pos = spawn_pos
	reset_hearts()
	save_game()
	get_tree().call_deferred("reload_current_scene")
	return true


# ---------------------------------------------------------------------------
# Save / load
# ---------------------------------------------------------------------------
func save_game() -> void:
	if preview_run:
		return
	var data := {
		"shards": shards,
		"collected": collected_shards,
		"suit_ready": suit_ready,
		"element": element,
		"level": level_number,
		"campaign_finished": campaign_finished,
		"layout_version": LAYOUT_VERSION,
		"checkpoint": [checkpoint_pos.x, checkpoint_pos.y],
	}
	var file := FileAccess.open(save_path, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data))


func load_game() -> void:
	if not FileAccess.file_exists(save_path):
		return
	var file := FileAccess.open(save_path, FileAccess.READ)
	if not file:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	var data: Dictionary = parsed
	shards = int(data.get("shards", 0))
	collected_shards.clear()
	var collected: Variant = data.get("collected", [])
	if typeof(collected) == TYPE_ARRAY:
		for id in collected:
			collected_shards.append(str(id))
	suit_ready = data.get("suit_ready", false) == true and part_mask() == Suit.FULL
	element = clampi(int(data.get("element", Suit.FIRE)), 0, Suit.ELEMENT_NAMES.size() - 1)
	hearts = max_hearts
	level_number = clampi(int(data.get("level", 1)), 1, Campaign.LEVEL_COUNT) if suit_ready else 1
	var completed: bool = data.get("campaign_finished", false) == true
	campaign_finished = level_number == Campaign.LEVEL_COUNT and completed
	# Older campaigns stopped at either level 20 or 25.
	if level_number in [20, 25] and completed:
		level_number += 1
		checkpoint_pos = spawn_pos
		return
	if level_number > 1 and int(data.get("layout_version", 1)) < LAYOUT_VERSION:
		checkpoint_pos = spawn_pos
		return
	var cp: Variant = data.get("checkpoint", [spawn_pos.x, spawn_pos.y])
	if typeof(cp) == TYPE_ARRAY and cp.size() == 2:
		checkpoint_pos = Vector2(float(cp[0]), float(cp[1]))


func restart_run() -> void:
	shards = 0
	collected_shards.clear()
	suit_ready = false
	element = Suit.FIRE
	level_number = 1
	campaign_finished = false
	hearts = max_hearts
	checkpoint_pos = spawn_pos
	level_finished = false
	shards_changed.emit(shards)
	suit_changed.emit()
	hearts_changed.emit(hearts)
	message_requested.emit("Mulai ulang")
	save_game()
	get_tree().reload_current_scene()
