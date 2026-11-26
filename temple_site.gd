extends Node2D

var progress: int = 0

func _draw() -> void:
	# Temple construction area
	draw_rect(
		Rect2(-60, -25, 120, 50),
		Color("#D9D9D9"),
		false,
		3.0
	)

	# Draw every brick already added to the temple
	for i in range(progress):
		draw_rect(
			Rect2(-50 + i * 26, 5, 24, 16),
			Color("#B7794A")
		)

func add_brick() -> void:
	progress += 1
	print("Temple progress: ", progress)

	queue_redraw()
