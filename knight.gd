extends Agent

func _draw() -> void:
	var points = PackedVector2Array([
		Vector2(0, -14),
		Vector2(-13, 13),
		Vector2(13, 13)
	])

	draw_colored_polygon(
		points,
		Color("#F1D23F")
	)
