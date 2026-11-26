extends Node2D

const STREAM_BASE_X := 230.0
const STREAM_AMPLITUDE := 28.0

func _draw() -> void:
	var points = PackedVector2Array()

	for y in range(-30, 700, 6):
		var x = STREAM_BASE_X + STREAM_AMPLITUDE * sin(float(y) / 92.0)
		points.append(Vector2(x, float(y)))

	# river bank / outer pale band
	draw_polyline(
		points,
		Color("#DCEFF2"),
		34.0,
		true
	)

	# water
	draw_polyline(
		points,
		Color("#9FD5E8"),
		22.0,
		true
	)
