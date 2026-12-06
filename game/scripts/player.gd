extends CharacterBody2D
## Character movement and hand-off to the separately animated visual.

enum State { GROUNDED, AIRBORNE, CLIMBING }

const GRAVITY := 1500.0
const MAX_FALL := 950.0
const RUN_SPEED := 300.0
const CLIMB_SPEED := 130.0
const CLIMB_SIDE_SPEED := 60.0
const JUMP_VELOCITY := -610.0
const COYOTE_TIME := 0.12
const JUMP_BUFFER := 0.12
const CROUCH_HEIGHT := 58.0
const CROUCH_SPEED := 112.0

const Suit := preload("res://scripts/cardboard_suit.gd")
const ElementStatus := preload("res://scripts/element_status.gd")
const ElementEffect := preload("res://scripts/element_effect.gd")

@onready var sprite: Node2D = $Sprite
@onready var collider: CollisionShape2D = $Collision

var state := State.GROUNDED
var facing := 1
var coyote := 0.0
var jump_buffer := 0.0
var was_airborne := false
var land_timer := 0.0
var invulnerable := 0.0
var hurt_timer := 0.0
var unlock_timer := 0.0
var ladder_contacts: Array[Area2D] = []
var power_cooldown := 0.0
var cast_timer := 0.0
var wind_used := false
var next_wind: int = ElementStatus.Wind.GUST
var crouched := false
var standing_shape: RectangleShape2D
var crouching_shape: RectangleShape2D
var headroom_shape: RectangleShape2D
var ladder_lock := 0.0


func _ready() -> void:
	add_to_group("player")
	standing_shape = collider.shape as RectangleShape2D
	crouching_shape = RectangleShape2D.new()
	crouching_shape.size = Vector2(standing_shape.size.x, CROUCH_HEIGHT)
	headroom_shape = RectangleShape2D.new()
	headroom_shape.size = Vector2(standing_shape.size.x - .6, standing_shape.size.y - CROUCH_HEIGHT - .6)
	Game.suit_changed.connect(_sync_visual)
	Game.respawn_requested.connect(_on_respawn_requested)
	_sync_visual()


func _on_respawn_requested() -> void:
	respawn(true)


func _sync_visual() -> void:
	sprite.parts = Game.part_mask()
	sprite.tint = Suit.COLORS[Game.element] if Game.suit_ready else Color("#93b46d")


func add_ladder(area: Area2D) -> void:
	if not ladder_contacts.has(area):
		ladder_contacts.append(area)


func remove_ladder(area: Area2D) -> void:
	ladder_contacts.erase(area)
	if state == State.CLIMBING and ladder_contacts.is_empty():
		state = State.AIRBORNE
		was_airborne = true


func bounce() -> void:
	velocity.y = -430.0
	state = State.AIRBORNE
	was_airborne = true


func play_unlock() -> void:
	unlock_timer = 0.55
	velocity = Vector2.ZERO


func _update_crouch(wanted: bool) -> void:
	if wanted == crouched:
		return
	if not wanted:
		var query := PhysicsShapeQueryParameters2D.new()
		query.shape = headroom_shape
		query.transform = Transform2D(0.0, global_position - Vector2(0, (standing_shape.size.y + CROUCH_HEIGHT) * .5))
		query.exclude = [get_rid()]
		query.collision_mask = collision_mask
		if not get_world_2d().direct_space_state.intersect_shape(query, 1).is_empty():
			return
	_set_crouch(wanted)


func _set_crouch(enabled: bool) -> void:
	crouched = enabled
	collider.shape = crouching_shape if crouched else standing_shape
	collider.position.y = -collider.shape.size.y * .5


func _physics_process(delta: float) -> void:
	invulnerable = maxf(0.0, invulnerable - delta)
	hurt_timer = maxf(0.0, hurt_timer - delta)
	unlock_timer = maxf(0.0, unlock_timer - delta)
	land_timer = maxf(0.0, land_timer - delta)
	power_cooldown = maxf(0.0, power_cooldown - delta)
	cast_timer = maxf(0.0, cast_timer - delta)
	ladder_lock = maxf(0.0, ladder_lock - delta)
	_blink()

	if Game.level_finished:
		velocity.x = move_toward(velocity.x, 0.0, 2000.0 * delta)
		_apply_gravity(delta)
		move_and_slide()
		sprite.pose(delta, "idle", velocity, facing, is_on_floor())
		return

	if global_position.y > 880.0:
		respawn(false)
		return

	if hurt_timer > 0.0 or unlock_timer > 0.0:
		velocity.x = move_toward(velocity.x, 0.0, 900.0 * delta)
		_apply_gravity(delta)
		move_and_slide()
		_update_animation(delta)
		return

	if state == State.CLIMBING:
		_climb(delta)
		return

	var input_x := Input.get_axis("move_left", "move_right")
	if absf(input_x) > 0.1:
		facing = 1 if input_x > 0.0 else -1

	var ladder_intent := ladder_lock <= 0.0 and not ladder_contacts.is_empty() and (
		Input.is_action_pressed("move_up") or Input.is_action_pressed("move_down"))
	var jump_pressed := Input.is_action_just_pressed("jump") or Input.is_action_just_pressed("jump_up")
	_update_crouch(is_on_floor() and Input.is_action_pressed("move_down") and not ladder_intent)
	if ladder_intent and not crouched:
		_enter_climb()
		return

	var acceleration := 4400.0 if input_x * velocity.x < 0.0 else 3300.0
	if is_zero_approx(input_x):
		acceleration = 3700.0 if is_on_floor() else 1050.0
	var max_speed := CROUCH_SPEED if crouched else RUN_SPEED
	velocity.x = move_toward(velocity.x, input_x * max_speed, acceleration * delta)

	if Input.is_action_just_pressed("cycle_element"):
		Game.cycle_element()
	if Input.is_action_just_pressed("element_power"):
		try_power()

	var on_floor := is_on_floor()
	coyote = COYOTE_TIME if on_floor else maxf(0.0, coyote - delta)
	jump_buffer = JUMP_BUFFER if jump_pressed and not crouched else maxf(0.0, jump_buffer - delta)
	if jump_buffer > 0.0 and coyote > 0.0 and not crouched:
		_jump()
	var jump_released := Input.is_action_just_released("jump") or Input.is_action_just_released("jump_up")
	if jump_released and not Input.is_action_pressed("jump") and not Input.is_action_pressed("jump_up") and velocity.y < 0.0:
		velocity.y *= 0.55

	_apply_gravity(delta)
	move_and_slide()

	if is_on_floor():
		wind_used = false
		if was_airborne:
			land_timer = 0.16
			if absf(velocity.x) < RUN_SPEED * 0.8:
				Sfx.play("land", -12.0)
		state = State.GROUNDED
		was_airborne = false
	else:
		state = State.AIRBORNE
		was_airborne = true

	_update_animation(delta)


func _apply_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity.y = minf(velocity.y + GRAVITY * delta, MAX_FALL)


func _jump() -> void:
	velocity.y = JUMP_VELOCITY
	coyote = 0.0
	jump_buffer = 0.0
	state = State.AIRBORNE
	was_airborne = true
	Sfx.play("jump", -10.0)


func _enter_climb() -> void:
	state = State.CLIMBING
	velocity = Vector2.ZERO
	if not ladder_contacts.is_empty():
		global_position.x = ladder_contacts[0].global_position.x
	Sfx.play("jump", -18.0)


func _climb(delta: float) -> void:
	var y := Input.get_axis("move_up", "move_down")
	var x := Input.get_axis("move_left", "move_right")
	velocity.y = y * CLIMB_SPEED
	velocity.x = x * CLIMB_SIDE_SPEED
	move_and_slide()

	if Input.is_action_just_pressed("jump"):
		state = State.AIRBORNE
		ladder_lock = .3
		velocity.y = JUMP_VELOCITY * 0.85
		was_airborne = true
	elif ladder_contacts.is_empty():
		state = State.AIRBORNE
		was_airborne = true

	_update_animation(delta)


func try_power() -> bool:
	if not Game.suit_ready or Game.level_finished or power_cooldown > 0.0 or state == State.CLIMBING or hurt_timer > 0.0 or unlock_timer > 0.0:
		return false
	if Game.element == Suit.WIND and not wind_used and not crouched:
		wind_used = true
		velocity.y = -705.0
		coyote = 0.0
		jump_buffer = 0.0
		state = State.AIRBORNE
		was_airborne = true
		Sfx.play("jump", -7.0)
	else:
		Sfx.play("collect", -13.0)

	var effect := ElementEffect.new()
	effect.element = Game.element
	effect.direction = facing
	effect.shooter = self
	if Game.element == Suit.WIND:
		effect.wind = next_wind
		next_wind = (next_wind + 1) % ElementStatus.Wind.size()
	get_parent().add_child(effect)
	effect.global_position = global_position + Vector2(facing * 27, -33 if crouched else -50)
	power_cooldown = 0.44 if Game.element == Suit.FIRE else 0.65
	cast_timer = 0.19
	return true


func _update_animation(delta: float) -> void:
	var target := "idle"
	if unlock_timer > 0.0:
		target = "unlock"
	elif hurt_timer > 0.0:
		target = "hurt"
	elif cast_timer > 0.0:
		target = "cast"
	elif state == State.CLIMBING:
		target = "climb"
	elif not is_on_floor():
		target = "jump"
	elif crouched:
		target = "crouch"
	elif land_timer > 0.0:
		target = "land"
	elif absf(velocity.x) > 20.0:
		target = "run"
	sprite.pose(delta, target, velocity, facing, is_on_floor())


func _blink() -> void:
	if invulnerable > 0.0:
		sprite.modulate.a = 0.45 + 0.55 * absf(sin(Time.get_ticks_msec() * 0.02))
	else:
		sprite.modulate.a = 1.0


func take_damage(source_position: Vector2) -> void:
	if invulnerable > 0.0 or unlock_timer > 0.0 or Game.level_finished:
		return
	var guarded := Game.armor > 0
	var remaining := Game.damage_player()
	invulnerable = 1.2
	hurt_timer = 0.3
	facing = -1 if source_position.x > global_position.x else 1
	velocity = Vector2(facing * 260.0, -300.0)
	Sfx.play("hit", -6.0)
	Game.message_requested.emit("Pelindung kardus penyok!" if guarded else "Aduh! Rider terkena hit")
	if remaining <= 0:
		respawn(true)


func respawn(reset_hearts: bool) -> void:
	_set_crouch(false)
	global_position = Game.checkpoint_pos
	velocity = Vector2.ZERO
	state = State.GROUNDED
	was_airborne = false
	hurt_timer = 0.0
	unlock_timer = 0.0
	land_timer = 0.0
	cast_timer = 0.0
	power_cooldown = 0.0
	wind_used = false
	coyote = 0.0
	jump_buffer = 0.0
	ladder_contacts.clear()
	invulnerable = 1.0
	if reset_hearts:
		Game.reset_health()
	_up_step_out_of_geometry()


func _up_step_out_of_geometry() -> void:
	# Nudge upward so a respawn inside a slope/corner settles cleanly.
	global_position.y -= 2.0
