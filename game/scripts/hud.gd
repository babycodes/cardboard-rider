extends CanvasLayer
const Suit := preload("res://scripts/cardboard_suit.gd")

const HEART_TEXTURE: Texture2D = preload("res://assets/level/ui/heart.png")

var shards_label: Label
var stage_label: Label
var hearts_row: HBoxContainer
var heart_icons: Array[TextureRect] = []
var hint_label: Label
var message_label: Label
var prompt_label: Label
var confirm_label: Label
var complete_panel: Control
var complete_title: Label
var complete_subtitle: Label
var level_label: Label
var boss_label: Label
var boss_bar: ProgressBar
var message_tween: Tween


func _ready() -> void:
	add_to_group("hud")
	_build()
	Game.suit_changed.connect(_on_suit_changed)
	Game.hearts_changed.connect(_on_hearts_changed)
	Game.message_requested.connect(flash_message)
	Game.confirm_requested.connect(show_confirm)
	Game.confirm_cleared.connect(clear_confirm)
	refresh()


func _build() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	var panel := PanelContainer.new()
	panel.position = Vector2(24, 20)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.14, 0.10, 0.07, 0.78)
	style.corner_radius_top_left = 12
	style.corner_radius_top_right = 12
	style.corner_radius_bottom_left = 12
	style.corner_radius_bottom_right = 12
	style.content_margin_left = 16
	style.content_margin_right = 16
	style.content_margin_top = 12
	style.content_margin_bottom = 12
	panel.add_theme_stylebox_override("panel", style)
	root.add_child(panel)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 6)
	panel.add_child(column)

	level_label = _label("", 21)
	column.add_child(level_label)
	shards_label = _label("Bagian kostum: 0/5", 22)
	stage_label = _label("Anak biasa", 22)
	column.add_child(shards_label)
	column.add_child(stage_label)

	hearts_row = HBoxContainer.new()
	hearts_row.add_theme_constant_override("separation", 4)
	column.add_child(hearts_row)
	for i in Game.max_hearts:
		var icon := TextureRect.new()
		icon.texture = HEART_TEXTURE
		icon.custom_minimum_size = Vector2(34, 30)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		hearts_row.add_child(icon)
		heart_icons.append(icon)

	var boss_panel := VBoxContainer.new()
	boss_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	boss_panel.offset_left = -210.0
	boss_panel.offset_right = 210.0
	boss_panel.offset_top = 22.0
	root.add_child(boss_panel)
	boss_label = _label("", 23)
	boss_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	boss_panel.add_child(boss_label)
	boss_bar = ProgressBar.new()
	boss_bar.custom_minimum_size.y = 16.0
	boss_bar.show_percentage = false
	boss_panel.add_child(boss_bar)
	boss_label.hide()
	boss_bar.hide()

	hint_label = _label("A/D atau ←/→ jalan · Space lompat · W/S tangga · E rakit · J jurus · U ganti elemen · R respawn · F2 ulang", 17)
	hint_label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	hint_label.offset_top = -42
	hint_label.offset_bottom = -12
	hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint_label.modulate = Color(1, 1, 1, 0.85)
	root.add_child(hint_label)

	prompt_label = _label("", 22)
	prompt_label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	prompt_label.offset_top = -92
	prompt_label.offset_bottom = -52
	prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt_label.modulate = Color(1.0, 0.92, 0.6, 1.0)
	root.add_child(prompt_label)

	confirm_label = _label("", 20)
	confirm_label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	confirm_label.offset_top = -134
	confirm_label.offset_bottom = -98
	confirm_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	confirm_label.modulate = Color(1.0, 0.72, 0.35, 1.0)
	confirm_label.visible = false
	root.add_child(confirm_label)

	message_label = _label("", 28)
	message_label.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	message_label.offset_top = 120
	message_label.offset_bottom = 170
	message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message_label.modulate = Color(1, 1, 1, 0)
	root.add_child(message_label)

	complete_panel = ColorRect.new()
	complete_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	complete_panel.color = Color(0.05, 0.03, 0.02, 0.62)
	complete_panel.visible = false
	root.add_child(complete_panel)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	complete_panel.add_child(center)
	var column2 := VBoxContainer.new()
	column2.add_theme_constant_override("separation", 20)
	center.add_child(column2)

	complete_title = _label("", 64)
	complete_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column2.add_child(complete_title)
	complete_subtitle = _label("", 24)
	complete_subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column2.add_child(complete_subtitle)


func set_level_title(number: int, area: String) -> void:
	level_label.text = "Level %02d  ·  %s" % [number, area]


func update_boss(title: String, current: int, maximum: int) -> void:
	boss_label.text = title
	boss_bar.max_value = maximum
	boss_bar.value = current
	boss_label.visible = current > 0
	boss_bar.visible = current > 0


func _label(text: String, size: int) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", Color(1.0, 0.96, 0.88))
	label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.7))
	label.add_theme_constant_override("shadow_offset_x", 2)
	label.add_theme_constant_override("shadow_offset_y", 2)
	return label


func refresh() -> void:
	_on_suit_changed()
	_on_hearts_changed(Game.hearts)


func _on_suit_changed() -> void:
	shards_label.text = "Bagian kostum: %d/5" % Game.part_count()
	if Game.suit_ready:
		stage_label.text = "Jurus %s  [J]" % Suit.ELEMENT_NAMES[Game.element]
		stage_label.modulate = Suit.COLORS[Game.element]
		return
	var slots: Array[String] = []
	var mask := Game.part_mask()
	for slot in Suit.PART_NAMES.size():
		slots.append("%s%s" % ["✓ " if mask & (1 << slot) else "· ", Suit.PART_NAMES[slot]])
	stage_label.text = "%s\n%s" % ["   ".join(slots.slice(0, 2)), "   ".join(slots.slice(2))]
	stage_label.modulate = Color.WHITE


func _on_hearts_changed(hearts: int) -> void:
	for i in heart_icons.size():
		heart_icons[i].modulate = Color(1, 1, 1, 1) if i < hearts else Color(0.2, 0.2, 0.2, 0.75)


func show_prompt(text: String) -> void:
	prompt_label.text = text


func flash_message(text: String) -> void:
	if text.is_empty():
		return
	message_label.text = text
	message_label.modulate.a = 1.0
	if message_tween and message_tween.is_valid():
		message_tween.kill()
	message_tween = create_tween()
	message_tween.tween_interval(1.4)
	message_tween.tween_property(message_label, "modulate:a", 0.0, 0.6)


func show_confirm(text: String) -> void:
	confirm_label.text = text
	confirm_label.visible = true


func clear_confirm() -> void:
	confirm_label.visible = false


func show_complete() -> void:
	complete_title.text = "KAMPANYE SELESAI!" if Game.campaign_finished else "LEVEL %02d SELESAI!" % Game.level_number
	complete_subtitle.text = "Kamu menyelesaikan 100 level dan menaklukkan 10 boss.\nF2 dua kali untuk bermain lagi." if Game.campaign_finished else "Tekan E untuk lanjut ke level %02d" % (Game.level_number + 1)
	complete_panel.visible = true
	prompt_label.text = ""
	message_label.modulate.a = 0.0
	clear_confirm()
