extends CharacterBody2D

signal defeated
signal health_changed(current: int, maximum: int)

const Layout := preload("res://scripts/campaign_layout.gd")
const Shot := preload("res://scripts/campaign_hazard.gd")
const Suit := preload("res://scripts/cardboard_suit.gd")
const SPECS := {
	"sprout": ["Pot Bot", Color("#88ae6e"), Vector2(61, 54), 2, 62.0],
	"beetle": ["Kumbang Lipat", Color("#aa6a58"), Vector2(92, 55), 3, 116.0],
	"hopper": ["Kelinci Pegas", Color("#eabb76"), Vector2(58, 76), 2, 87.0],
	"kite": ["Pari Layang", Color("#a4c9dc"), Vector2(84, 50), 2, 95.0],
	"shield": ["Penjaga Perisai", Color("#b97d66"), Vector2(79, 71), 3, 77.0],
	"dart": ["Kometa Kertas", Color("#ccba7b"), Vector2(76, 47), 2, 121.0],
}
const INK := Color("#473344")

var kind := "sprout"
var roam := 150.0
var home := Vector2.ZERO
var player: CharacterBody2D
var hitbox: Area2D
var size := Vector2.ZERO
var stride_speed := 0.0
var base_paint := Color.WHITE
var royal_profile: Array = []
var chapter_index := -1
var health := 0
var maximum := 0
var display_title := ""
var airborne := false
var boss := false
var mini_boss := false
var direction := -1.0
var age := 0.0
var pause := 0.0
var invulnerability := 0.0
var attack_time := 1.5
var warning := 0.0
var hop_time := 0.8


func _ready() -> void:
	chapter_index = Layout.boss_index(kind)
	airborne = Layout.is_airborne(kind)
	if chapter_index >= 0:
		royal_profile = Layout.BOSSES[chapter_index]
		boss = kind == royal_profile[0]
		mini_boss = not boss
		display_title = royal_profile[1] if boss else royal_profile[2]
		base_paint = Color(royal_profile[3])
		size = (Vector2(154, 102) if airborne else Vector2(150, 149)) if boss else (Vector2(87, 61) if airborne else Vector2(82, 82))
		maximum = 8 + chapter_index * 2 if boss else 3
		stride_speed = (108.0 if airborne else 102.0) + chapter_index * 3.5 if boss else (93.0 if airborne else 83.0)
	else:
		var spec: Array = SPECS[kind]
		display_title = spec[0]
		base_paint = spec[1]
		size = spec[2]
		maximum = spec[3]
		stride_speed = spec[4]
	health = maximum
	home = global_position
	add_to_group("enemy")
	var center := Vector2(0, -size.y * .5)
	_attach_rectangle(self, center, size)
	hitbox = Area2D.new()
	hitbox.collision_layer = 0
	hitbox.collision_mask = 1
	_attach_rectangle(hitbox, center, size + Vector2(12, 18))
	add_child(hitbox)
	player = get_tree().get_first_node_in_group("player") as CharacterBody2D


func _attach_rectangle(node: CollisionObject2D, center: Vector2, extent: Vector2) -> void:
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = extent
	collision.shape = shape
	collision.position = center
	node.add_child(collision)


func _physics_process(delta: float) -> void:
	age += delta
	invulnerability = maxf(invulnerability - delta, 0.0)
	pause = maxf(pause - delta, 0.0)
	var active := is_instance_valid(player) and absf(player.global_position.x - global_position.x) < 700.0
	if (boss or mini_boss) and active and pause <= 0.0:
		_update_attack(delta)
	_move(delta, active)
	if is_instance_valid(player) and hitbox.overlaps_body(player):
		var player_on_top := player.global_position.y < global_position.y - size.y + 12.0
		if player_on_top and player.velocity.y > 45.0:
			if _hit(1):
				player.bounce()
		elif not player_on_top and pause <= 0.0:
			player.take_damage(global_position)
	queue_redraw()


func _move(delta: float, active: bool) -> void:
	if absf(global_position.x - home.x) >= roam:
		direction = -signf(global_position.x - home.x)
	var speed := stride_speed
	if kind == "beetle" and active:
		speed *= 1.35
	elif kind == "dart":
		speed *= 1.0 + 0.38 * sin(age * 4.7)
	velocity.x = direction * speed if active and pause <= 0.0 and warning <= 0.0 else 0.0
	if airborne:
		var hover := sin(age * (1.2 if boss else 3.0)) * (33.0 if boss else 26.0)
		velocity.y = (home.y + hover - global_position.y) * 5.0 if pause <= 0.0 else 0.0
	else:
		velocity.y = minf(velocity.y + 1500.0 * delta, 900)
		if kind == "hopper" and active and pause <= 0.0:
			hop_time -= delta
			if hop_time <= 0.0 and is_on_floor():
				velocity.y = -390.0
				hop_time = 1.15
	var moving := not is_zero_approx(velocity.x)
	move_and_slide()
	if is_on_wall() and moving:
		direction *= -1


func _update_attack(delta: float) -> void:
	if warning > 0.0:
		warning -= delta
		if warning <= 0.0:
			warning = 0.0
			_fire()
		return
	attack_time -= delta
	if attack_time <= 0.0:
		warning = 0.64 if airborne else 0.77


func _fire() -> void:
	var rhythm: float = royal_profile[6]
	var aimed_side := 1.0 if player.global_position.x >= global_position.x else -1.0
	if mini_boss:
		attack_time = 3.3
		if airborne:
			_spawn_shot(Vector2(aimed_side * 0.35, 1.0).normalized() * 305.0, Vector2(0, -9))
		else:
			_spawn_shot(Vector2(aimed_side * 325.0, 0), Vector2(aimed_side * (size.x * .5 + 10), -23))
		return

	var bolts: int = royal_profile[4]
	var speed: float = royal_profile[5]
	attack_time = rhythm * (0.72 if health * 2 <= maximum else 1.0)
	if airborne:
		var aim := clampf((player.global_position.x - global_position.x) / 320.0, -0.80, 0.80)
		var spread := minf(1.12, .6 + chapter_index * .055)
		for i in bolts:
			var angle := lerpf(-spread, spread, float(i) / (bolts - 1))
			_spawn_shot(Vector2(aim + angle, 1.0).normalized() * speed, Vector2(0, -13))
	else:
		for i in bolts:
			var side := aimed_side if i % 2 == 0 else -aimed_side
			var height := -28.0 - (i / 2) * 46.0
			_spawn_shot(Vector2(side * speed, 0), Vector2(side * (size.x * .5 + 14), height))


func _spawn_shot(speed: Vector2, offset: Vector2) -> void:
	var shot := Shot.new()
	shot.speed = speed
	shot.originator = self
	shot.sky = airborne
	if boss:
		shot.add_to_group("boss_hazard")
	get_parent().add_child(shot)
	shot.global_position = global_position + offset


func take_element_hit(element: int) -> void:
	if element == Suit.ICE and health > 0:
		pause = 0.52 if boss else 2.2
	if element == Suit.FIRE or (element == Suit.ICE and not boss):
		_hit(1)


func _hit(amount: int) -> bool:
	if health <= 0 or invulnerability > 0.0:
		return false
	health = maxi(0, health - amount)
	invulnerability = 0.26
	health_changed.emit(health, maximum)
	Sfx.play("hit", -8.0)
	if health == 0:
		defeated.emit()
		queue_free()
	return true


func _draw() -> void:
	var paint := base_paint
	if pause > 0.0:
		paint = paint.lerp(Color("#b3ecff"), 0.7)
	if invulnerability > 0.0 or warning > 0.0:
		paint = paint.lerp(Color("#ffdeb4"), 0.42 if invulnerability > 0.0 else 0.32 + 0.18 * sin(age * 38.0))
	var w := size.x * .46
	var h := size.y
	var center := Vector2(0, -h * .52)
	var leg := sin(age * 16.0) * 4.0 if absf(velocity.x) > 0.0 else 0.0
	if airborne:
		var flap := sin(age * 19.0) * 13.0
		for side in [-1, 1]:
			_shape([center + Vector2(side * w * .54, 6), center + Vector2(side * w, -18 - flap),
				center + Vector2(side * w * .83, 15), center + Vector2(side * w * .40, 23)], paint.lightened(.28))
	elif kind == "hopper":
		draw_polyline(PackedVector2Array([Vector2(0, -34), Vector2(-14, -25),
			Vector2(12, -17), Vector2(-12, -9), Vector2(0, -4)]), INK, 4.0, true)
	else:
		for side in [-1, 1]:
			_disc(Vector2(side * w * .55 + leg * side, -7), 8.0 if not boss else 13.0, Color("#8e624f"))
	if kind == "sprout":
		for side in [-1, 1]:
			_disc(Vector2(side * 12, -h + 7), 12, paint.lightened(.24))
	if kind == "hopper":
		for side in [-1, 1]:
			_shape([Vector2(side * 9, -h + 21), Vector2(side * 21, -h + 6), Vector2(side * 26, -h),
				Vector2(side * 27, -h + 28)], paint.lightened(.15))
	var royals := boss or mini_boss
	var top := -h + (21 if kind == "hopper" else (24 if royals else 9))
	_shape([Vector2(-w * .76, top), Vector2(w * .73, top), Vector2(w, top + 14),
		Vector2(w * .84, -12), Vector2(-w * .83, -12), Vector2(-w, top + 14)], paint)
	if royals:
		var crest: int = royal_profile[7]
		var spikes := 3 + crest % 4
		var outline: Array[Vector2] = [Vector2(-w * .68, top + 6)]
		for i in spikes * 2 + 1:
			var x := lerpf(-w * .68, w * .68, float(i) / (spikes * 2))
			var y := top - (6.0 if i % 2 == 0 else 22.0 + crest % 3 * 3.0)
			outline.append(Vector2(x, y))
		outline.append(Vector2(w * .68, top + 6))
		_shape(outline, Color("#f0c77c").lerp(paint.lightened(.42), crest * .06))
		if crest >= 2:
			_disc(Vector2(0, top - 3), 5.0 if mini_boss else 8.0, paint.lightened(.37))
	if kind == "beetle":
		draw_line(Vector2(0, top + 2), Vector2(0, -17), INK, 3.0, true)
		for side in [-1, 1]:
			_disc(Vector2(side * w * .69, -23), 6, paint.darkened(.23))
	var eye_y := maxf(top + 14, center.y)
	var eye_dx := w * .25
	for side in [-1, 1]:
		_disc(Vector2(side * eye_dx + direction * 4, eye_y), 7 if boss else 4.7, Color("#ffeaca"))
		draw_circle(Vector2(side * eye_dx + direction * 5, eye_y + 1), 2.3, INK, true, -1, true)
	draw_line(Vector2(-w * .14, eye_y + 13), Vector2(w * .14, eye_y + 13), INK, 2.2, true)

	if kind == "shield":
		_shape([Vector2(-12, -31), Vector2(12, -31), Vector2(10, -20), Vector2(0, -14),
			Vector2(-10, -20)], Color("#f0c787"))
	elif kind == "dart":
		draw_line(Vector2(-w * .66, -20), Vector2(w * .66, -20), Color("#fff5ba"), 3.0, true)
	if not boss:
		for i in maximum:
			var pip := Vector2((i - (maximum - 1) * .5) * 11.0, -h - 10.0)
			_disc(pip, 3.8, Color("#f9d68d") if i < health else Color("#7a6878"))


func _disc(at: Vector2, radius: float, fill: Color) -> void:
	draw_circle(at, radius, fill, true, -1, true)
	draw_circle(at, radius, INK, false, 2.4, true)


func _shape(points: Array[Vector2], fill: Color) -> void:
	var polygon := PackedVector2Array(points)
	draw_colored_polygon(polygon, fill)
	polygon.append(polygon[0])
	draw_polyline(polygon, INK, 2.6, true)
