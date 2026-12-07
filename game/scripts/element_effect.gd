extends Node2D
## Short-lived projectile or wind trail. Collision only applies to projectiles.

const Suit := preload("res://scripts/cardboard_suit.gd")
var element := Suit.FIRE
var direction := 1
var shooter: CollisionObject2D
var age := 0.0
var duration := 0.77


func _physics_process(delta: float) -> void:
	age += delta
	if age >= duration:
		queue_free()
		return
	if element != Suit.WIND:
		var destination := global_position + Vector2(direction * 675.0 * delta, 0)
		var ray := PhysicsRayQueryParameters2D.create(global_position, destination, 1, [shooter.get_rid()])
		var hit := get_world_2d().direct_space_state.intersect_ray(ray)
		if hit.is_empty():
			global_position = destination
		else:
			var target: Object = hit.collider
			if target.has_method("take_element_hit"):
				target.take_element_hit(element)
			queue_free()
			return
	queue_redraw()


func _draw() -> void:
	var color: Color = Suit.COLORS[element]
	match element:
		Suit.FIRE:
			var trail := PackedVector2Array([Vector2(-34 * direction, 0), Vector2(-6 * direction, -10), Vector2(4 * direction, 11)])
			draw_colored_polygon(trail, color.darkened(0.18))
			draw_circle(Vector2.ZERO, 12, color, true, -1, true)
			draw_circle(Vector2(3 * direction, -2), 6, Color("#ffe998"), true, -1, true)
		Suit.ICE:
			draw_colored_polygon(PackedVector2Array([Vector2(-13, 0), Vector2(0, -11), Vector2(13, 0), Vector2(0, 11)]), color)
			draw_line(Vector2(-23 * direction, 0), Vector2(9 * direction, 0), Color("#e7fbff"), 2.5, true)
		Suit.WIND:
			color.a = 1.0 - age / duration
			for i in 3:
				draw_arc(Vector2(0, -i * 8), 15.0 + age * 85.0 + i * 6.0, 0.22, 3.02, 28, color, 3.0, true)
