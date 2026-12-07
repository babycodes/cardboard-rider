extends CanvasLayer
## On-screen controls for phones (shown when a touch screen is detected).

const MARGIN := 30.0
const SMALL := 56.0
const STEP := 66.0

var board: Control
var buttons: Array[Dictionary] = []
var touches := {}
var hold_counts := {}
var enabled := false


func _ready() -> void:
	layer = 20
	board = Control.new()
	board.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	board.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(board)
	board.draw.connect(_draw_buttons)
	enabled = _detect_touch()
	visible = enabled
	if enabled:
		_layout()
		get_viewport().size_changed.connect(_layout)


func _detect_touch() -> bool:
	if OS.get_environment("KARDUS_TOUCH") == "1":
		return true
	if DisplayServer.is_touchscreen_available():
		return true
	# Web builds target phones; show the touch pad (desktop players can still click it).
	if OS.has_feature("web"):
		return true
	return false


func _layout() -> void:
	var size := get_viewport().get_visible_rect().size
	var w := size.x
	var h := size.y
	buttons = [
		_btn("<", "move_left", Rect2(MARGIN, h - 96.0, 66.0, 66.0)),
		_btn(">", "move_right", Rect2(MARGIN + 76.0, h - 96.0, 66.0, 66.0)),
		_btn("v", "move_down", Rect2(MARGIN + 38.0, h - 172.0, 66.0, 66.0)),
		_btn("^", "move_up", Rect2(MARGIN + 38.0, h - 248.0, 66.0, 66.0)),
		_btn("JUMP", "jump", Rect2(w - 470.0, h - 182.0, 96.0, 96.0)),
		_btn("E", "interact", Rect2(w - MARGIN - SMALL, h - 166.0, SMALL, SMALL)),
		_btn("J", "element_power", Rect2(w - MARGIN - SMALL - STEP, h - 166.0, SMALL, SMALL)),
		_btn("K", "ultimate", Rect2(w - MARGIN - SMALL - STEP * 2.0, h - 166.0, SMALL, SMALL)),
		_btn("U", "cycle_element", Rect2(w - MARGIN - SMALL - STEP * 3.0, h - 166.0, SMALL, SMALL)),
		_btn("C", "stealth", Rect2(w - MARGIN - SMALL - STEP * 4.0, h - 166.0, SMALL, SMALL)),
		_btn("R", "respawn", Rect2(w - MARGIN - SMALL, h - 94.0, SMALL, SMALL)),
		_btn("M1", "primary_attack", Rect2(w - MARGIN - SMALL - STEP, h - 94.0, SMALL, SMALL)),
		_btn("V", "dragon_pincer", Rect2(w - MARGIN - SMALL - STEP * 2.0, h - 94.0, SMALL, SMALL)),
		_btn("G", "blue_fox", Rect2(w - MARGIN - SMALL - STEP * 3.0, h - 94.0, SMALL, SMALL)),
		_btn("F", "void", Rect2(w - MARGIN - SMALL - STEP * 4.0, h - 94.0, SMALL, SMALL)),
	]
	board.queue_redraw()


func _btn(label: String, action: String, rect: Rect2) -> Dictionary:
	return {"label": label, "action": action, "rect": rect}


func _draw_buttons() -> void:
	var font := ThemeDB.fallback_font
	for button in buttons:
		var rect: Rect2 = button.rect
		var active := int(hold_counts.get(button.action, 0)) > 0
		var fill := Color(0.22, 0.18, 0.34, 0.55) if active else Color(0.06, 0.04, 0.09, 0.5)
		var border := Color(1.0, 0.95, 0.65, 0.95) if active else Color(1.0, 1.0, 1.0, 0.32)
		var style := StyleBoxFlat.new()
		style.bg_color = fill
		style.border_color = border
		style.set_border_width_all(2)
		style.set_corner_radius_all(16)
		board.draw_style_box(style, rect)
		var label: String = button.label
		var font_size := 22 if label.length() <= 2 else 15
		var text_pos := Vector2(rect.position.x, rect.position.y + rect.size.y * 0.5 + font_size * 0.36)
		board.draw_string(font, text_pos, label, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, font_size,
			Color(1, 1, 1, 0.92))


func _input(event: InputEvent) -> void:
	if not enabled:
		return
	if event is InputEventScreenTouch:
		if event.pressed:
			_press_at(event.index, event.position)
		else:
			_release_index(event.index)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_press_at(-1, event.position)
		else:
			_release_index(-1)


func _press_at(index: int, position: Vector2) -> void:
	if touches.has(index):
		_release_index(index)
	for button in buttons:
		var rect: Rect2 = button.rect
		if rect.has_point(position):
			touches[index] = button.action
			_press(button.action)
			board.queue_redraw()
			return


func _release_index(index: int) -> void:
	if not touches.has(index):
		return
	var action: String = touches[index]
	touches.erase(index)
	_release(action)
	board.queue_redraw()


func _press(action: String) -> void:
	hold_counts[action] = int(hold_counts.get(action, 0)) + 1
	if hold_counts[action] == 1:
		Input.action_press(action)


func _release(action: String) -> void:
	if not hold_counts.has(action):
		return
	hold_counts[action] = int(hold_counts[action]) - 1
	if hold_counts[action] <= 0:
		hold_counts.erase(action)
		Input.action_release(action)


func _notification(what: int) -> void:
	if what == NOTIFICATION_EXIT_TREE or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		for action in hold_counts.keys():
			Input.action_release(action)
		hold_counts.clear()
		touches.clear()
