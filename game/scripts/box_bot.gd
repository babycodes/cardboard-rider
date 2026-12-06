extends CharacterBody2D
## Patrolling cardboard robot. Jump on it to flatten it; touching it hurts.

const Suit := preload("res://scripts/cardboard_suit.gd")

const GRAVITY := 1500.0
const SPEED := 95.0
const SPRITE_SCALE := 0.5
const MAX_HEALTH := 2

const FRAMES := {
	"idle": [1, 7, 13, 19, 25],
	"hop": [1, 5, 9, 13, 17, 21],
}

@export var patrol_left := 1380.0
@export var patrol_right := 1900.0

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var hitbox: Area2D = $Hitbox

var direction := -1.0
var defeated := false
var frozen := 0.0
var health := MAX_HEALTH
var hit_flash := 0.0


func _ready() -> void:
	add_to_group("enemy")
	sprite.sprite_frames = _build_frames()
	sprite.scale = Vector2(SPRITE_SCALE, SPRITE_SCALE)
	sprite.position = Vector2(0, -218.0 * SPRITE_SCALE)
	sprite.play("hop")
	hitbox.body_entered.connect(_on_hitbox_body_entered)


func _build_frames() -> SpriteFrames:
	var frames := SpriteFrames.new()
	frames.remove_animation("default")
	for anim in FRAMES:
		frames.add_animation(anim)
		frames.set_animation_loop(anim, true)
		frames.set_animation_speed(anim, 8.0 if anim == "hop" else 5.0)
		for frame_no in FRAMES[anim]:
			var path := "res://assets/sprites/box_bot/Box_Bot_S4_%s_%03d.png" % [anim.capitalize(), frame_no]
			var tex: Texture2D = load(path)
			if tex:
				frames.add_frame(anim, tex)
	return frames


func _physics_process(delta: float) -> void:
	if defeated:
		return
	frozen = maxf(0.0, frozen - delta)
	hit_flash = maxf(0.0, hit_flash - delta)
	sprite.modulate = Color("#81e4ff") if frozen > 0.0 else (Color("#ffbdb2") if hit_flash > 0.0 else Color.WHITE)
	sprite.speed_scale = 0.0 if frozen > 0.0 else 1.0
	velocity.y = minf(velocity.y + GRAVITY * delta, 950.0)
	velocity.x = 0.0 if frozen > 0.0 else direction * SPEED

	if global_position.x <= patrol_left:
		direction = 1.0
	elif global_position.x >= patrol_right:
		direction = -1.0

	sprite.flip_h = direction < 0.0
	move_and_slide()


func _on_hitbox_body_entered(body: Node2D) -> void:
	if defeated or not body.is_in_group("player"):
		return
	var from_above: bool = body.global_position.y < global_position.y - 40.0 and body.velocity.y > 80.0
	if from_above:
		_defeat(body)
	elif frozen <= 0.0:
		body.take_damage(global_position)


func take_element_hit(element: int) -> void:
	if defeated or element not in [Suit.FIRE, Suit.ICE]:
		return
	if element == Suit.ICE:
		frozen = 2.2
		Game.message_requested.emit("Box Bot membeku!")
	health -= 1
	hit_flash = .15
	queue_redraw()
	if health == 0:
		_defeat(null)
	else:
		Sfx.play("hit", -8.0)


func _draw() -> void:
	if defeated:
		return
	for i in MAX_HEALTH:
		var pip := Vector2((i - (MAX_HEALTH - 1) * .5) * 11.0, -173.0)
		draw_circle(pip, 5.0, Color("#473344"), true, -1, true)
		draw_circle(pip, 3.4, Color("#f9d68d") if i < health else Color("#7a6878"), true, -1, true)


func _defeat(player: Node2D) -> void:
	defeated = true
	health = 0
	queue_redraw()
	$Collision.set_deferred("disabled", true)
	set_physics_process(false)
	velocity = Vector2.ZERO
	Sfx.play("hit", -4.0)
	if is_instance_valid(player) and player.has_method("bounce"):
		player.bounce()
	Game.message_requested.emit("Box Bot terlipat!")
	var tween := create_tween()
	tween.tween_property(sprite, "scale", Vector2(SPRITE_SCALE * 1.3, SPRITE_SCALE * 0.25), 0.25)
	tween.tween_interval(0.2)
	tween.tween_property(self, "modulate:a", 0.0, 0.2)
	tween.tween_callback(queue_free)
