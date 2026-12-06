extends Node2D

var speed := Vector2.ZERO
var originator: CollisionObject2D
var sky := false
var lifetime := 2.1


func _physics_process(delta: float) -> void:
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()
		return
	var destination := global_position + speed * delta
	var omit: Array[RID] = []
	if is_instance_valid(originator):
		omit.append(originator.get_rid())
	var ray := PhysicsRayQueryParameters2D.create(global_position, destination, 1, omit)
	var hit := get_world_2d().direct_space_state.intersect_ray(ray)
	if not hit.is_empty():
		var target: Object = hit.collider
		if target.has_method("take_damage") and target.is_in_group("player"):
			target.take_damage(global_position)
		queue_free()
	else:
		global_position = destination


func _draw() -> void:
	var tail := -speed.normalized() * 16.0
	draw_line(tail, Vector2.ZERO, Color("#e2b1f3") if sky else Color("#fa9d6d"), 8.0, true)
	draw_circle(Vector2.ZERO, 7.5, Color("#fff2b2"), true, -1, true)
