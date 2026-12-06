extends Node2D

const Layout := preload("res://scripts/campaign_layout.gd")

var biome := 0
var width := 0.0


func _draw() -> void:
	# Repeat big landscape shapes at world scale. These silhouettes have no collision.
	var ridge := Color(Layout.RIDGE[biome])
	for x in range(-480, ceili(width) + 600, 270):
		var t := float(x)
		var rise := 45.0 * sin(float(x) * .021)
		var far := ridge.lerp(Color(Layout.SKY[biome]), 0.32)
		draw_colored_polygon(PackedVector2Array([Vector2(t, 650), Vector2(t + 28, 418 + rise),
			Vector2(t + 140, 334 + rise), Vector2(t + 284, 428 + rise),
			Vector2(t + 370, 650)]), far if x % 540 == 60 else ridge)
		match biome:
			0:
				var house := Rect2(t + 96, 505 + rise, 112, 145)
				draw_rect(house, Color("#997653"))
				draw_colored_polygon(PackedVector2Array([house.position - Vector2(18, 0),
					house.position + Vector2(54, -67), house.position + Vector2(129, 0)]), Color("#805944"))
				draw_rect(Rect2(house.position + Vector2(36, 49), Vector2(34, 40)), Color("#e2b674"))
			1:
				var foot := Vector2(t + 125, 680)
				var crown := foot - Vector2(0, 175 + rise)
				draw_line(foot, crown, Color("#586663"), 25, true)
				for offset in [Vector2(-33, 13), Vector2(33, 5), Vector2(0, -37)]:
					draw_circle(crown + offset, 56, Color("#68886e"), true, -1, true)
			2:
				for i in 3:
					draw_rect(Rect2(t + 55 + i * 58, 504.0 + rise - i * 17.0, 36, 146 + i * 17.0), Color("#a17665"))
				draw_rect(Rect2(t + 47, 496 + rise, 196, 16), Color("#966052"))
			3:
				var cloud := Vector2(t + 102, 335 + rise)
				for offset in [Vector2(-44, 10), Vector2(33, 7), Vector2(0, -10)]:
					draw_circle(cloud + offset, 41, Color("#dce8f2"), true, -1, true)
				draw_colored_polygon(PackedVector2Array([cloud + Vector2(-83, 35), cloud + Vector2(78, 35),
					cloud + Vector2(40, 75), cloud + Vector2(-15, 97)]), Color("#7c83ab"))
