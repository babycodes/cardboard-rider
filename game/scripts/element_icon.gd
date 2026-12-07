extends Control
## Small element emblem: flame, snowflake, or wind swirl.

const Suit := preload("res://scripts/cardboard_suit.gd")

var element := 0
var enabled := true


func _ready() -> void:
	custom_minimum_size = Vector2(30, 30)
	tooltip_text = "J: pakai jurus · U: ganti elemen"
	queue_redraw()


func _draw() -> void:
	var center := size * 0.5
	var color: Color = Suit.COLORS[element]
	if not enabled:
		color.a = 0.3
	draw_circle(center, 13.0, Color(0.16, 0.12, 0.10, 0.9))
	draw_circle(center, 13.0, color, false, 2.0, true)
	if not enabled:
		draw_line(center + Vector2(-8, 8), center + Vector2(8, -8), Color(1, 1, 1, 0.35), 1.5, true)

	match element:
		0:  # Api
			var flame := PackedVector2Array([
				center + Vector2(0, -9),
				center + Vector2(6, -1),
				center + Vector2(3, 7),
				center + Vector2(-3, 7),
				center + Vector2(-6, -1),
			])
			draw_colored_polygon(flame, color)
			draw_circle(center + Vector2(0, 4), 3.0, Color(1.0, 0.92, 0.6, 0.85 if enabled else 0.3))
		1:  # Es
			for i in 6:
				var angle := TAU * i / 6.0
				var tip := center + Vector2(cos(angle), sin(angle)) * 8.5
				draw_line(center, tip, color, 2.0, true)
				var branch := center + Vector2(cos(angle), sin(angle)) * 5.5
				var side := angle + PI * 0.5
				draw_line(branch, branch + Vector2(cos(side), sin(side)) * 2.5, color, 1.4, true)
				draw_line(branch, branch - Vector2(cos(side), sin(side)) * 2.5, color, 1.4, true)
			draw_circle(center, 2.2, color)
		2:  # Angin
			draw_arc(center + Vector2(0, 3), 7.0, 0.15, 3.35, 14, color, 2.2, true)
			draw_arc(center + Vector2(3.5, -3.5), 4.5, 2.5, 6.1, 12, color, 1.8, true)
		3:  # Portal
			for i in 3:
				draw_arc(center, 3.0 + i * 3.2, 0.4 + i * 0.9, 4.4 + i * 0.9, 16, color, 1.7, true)
			draw_circle(center, 1.8, color)
		4:  # Naga
			var head := PackedVector2Array([
				center + Vector2(-8, -4), center + Vector2(9, 0), center + Vector2(-8, 6),
			])
			draw_colored_polygon(head, color)
			draw_line(center + Vector2(-3, -5), center + Vector2(2, -11), color, 1.8, true)
			draw_circle(center + Vector2(2, -1), 1.6, Color(1.0, 0.95, 0.75, 0.95 if enabled else 0.35))
		5:  # Cahaya
			draw_circle(center, 4.2, color)
			for i in 8:
				var angle := TAU * i / 8.0
				draw_line(center + Vector2(cos(angle), sin(angle)) * 6.0,
					center + Vector2(cos(angle), sin(angle)) * 10.5, color, 1.7, true)
