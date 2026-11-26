extends Node2D

const WORLD_SIZE := Vector2(1152, 648)

# Clearing (central open area)
const CLEARING_CENTER := Vector2(640, 325)
const CLEARING_RADIUS := Vector2(220, 175)

# Stream parameters (should match stream.gd)
const STREAM_BASE_X := 230.0
const STREAM_AMPLITUDE := 28.0
const STREAM_BUFFER := 44.0

const TREE_SPACING := 38
const TREE_MARGIN := 24

var trees: Array = []


const PATH_CELL_SIZE := 8
const PATH_AGENT_RADIUS := 16.0

var navigation_grid := AStarGrid2D.new()


func _ready() -> void:
	generate_forest()
	setup_navigation()
	queue_redraw()

func generate_forest() -> void:
	trees.clear()

	var rng = RandomNumberGenerator.new()
	rng.seed = 20261117

	var row_index := 0

	for y in range(TREE_MARGIN, int(WORLD_SIZE.y) - TREE_MARGIN, TREE_SPACING):
		var row_offset := 0.0
		if row_index % 2 == 1:
			row_offset = TREE_SPACING * 0.5

		for x in range(TREE_MARGIN, int(WORLD_SIZE.x) - TREE_MARGIN, TREE_SPACING):
			var base_x = float(x) + row_offset

			if base_x > WORLD_SIZE.x - TREE_MARGIN:
				continue

			# stronger random jitter to break the grid feeling
			var tree_position = Vector2(
				base_x + rng.randf_range(-12.0, 12.0),
				float(y) + rng.randf_range(-12.0, 12.0)
			)

			# skip trees in the central clearing
			if is_in_clearing(tree_position):
				continue

			# skip trees too close to the stream
			if is_near_stream(tree_position):
				continue

			# local density modulation: creates clumps / sparse patches
			var density = 0.88 + 0.10 * sin(tree_position.x * 0.018) * cos(tree_position.y * 0.021)

			if rng.randf() > density:
				continue

			# random size variation to make trees feel less identical
			trees.append({
				"pos": tree_position,
				"tree_w": rng.randf_range(38.0, 46.0),
				"tree_h": rng.randf_range(58.0, 74.0),
				"trunk_h": rng.randf_range(7.0, 10.0)
			})

		row_index += 1

func is_in_clearing(pos: Vector2) -> bool:
	# elliptical clearing with slight organic wobble
	var local = pos - CLEARING_CENTER

	var wobble = 1.0 \
		+ 0.08 * sin(pos.x * 0.022) \
		+ 0.06 * cos(pos.y * 0.027)

	var rx = CLEARING_RADIUS.x * wobble
	var ry = CLEARING_RADIUS.y * wobble

	var normalized = (local.x * local.x) / (rx * rx) + (local.y * local.y) / (ry * ry)

	return normalized < 1.0

func is_near_stream(pos: Vector2) -> bool:
	var stream_x = STREAM_BASE_X + STREAM_AMPLITUDE * sin(pos.y / 92.0)
	return absf(pos.x - stream_x) < STREAM_BUFFER

func _draw() -> void:
	for tree in trees:
		var pos: Vector2 = tree["pos"]
		var tree_w: float = tree["tree_w"]
		var tree_h: float = tree["tree_h"]
		var trunk_h: float = tree["trunk_h"]

		# --- trunk ---
		draw_rect(
			Rect2(
				pos.x - 2.5,
				pos.y + tree_h * 0.15,
				5.0,
				trunk_h
			),
			Color("#8E6F57")
		)

		# --- pine layers ---
		var top_y = pos.y - tree_h * 0.55

		# top layer
		draw_colored_polygon(
			PackedVector2Array([
				Vector2(pos.x, top_y),
				Vector2(pos.x - tree_w * 0.22, top_y + tree_h * 0.28),
				Vector2(pos.x + tree_w * 0.22, top_y + tree_h * 0.28)
			]),
			Color("#76B48A")
		)

		# middle layer
		draw_colored_polygon(
			PackedVector2Array([
				Vector2(pos.x, top_y + tree_h * 0.12),
				Vector2(pos.x - tree_w * 0.34, top_y + tree_h * 0.48),
				Vector2(pos.x + tree_w * 0.34, top_y + tree_h * 0.48)
			]),
			Color("#6AA77D")
		)

		# bottom layer
		draw_colored_polygon(
			PackedVector2Array([
				Vector2(pos.x, top_y + tree_h * 0.24),
				Vector2(pos.x - tree_w * 0.50, top_y + tree_h * 0.72),
				Vector2(pos.x + tree_w * 0.50, top_y + tree_h * 0.72)
			]),
			Color("#5E9C73")
		)

		# small highlight on upper-left
		draw_colored_polygon(
			PackedVector2Array([
				Vector2(pos.x - tree_w * 0.08, top_y + tree_h * 0.12),
				Vector2(pos.x - tree_w * 0.24, top_y + tree_h * 0.34),
				Vector2(pos.x - tree_w * 0.02, top_y + tree_h * 0.34)
			]),
			Color("#A8D8A8")
		)


func is_blocked(world_position: Vector2, agent_radius: float) -> bool:
	var local_position = to_local(world_position)

	for tree in trees:
		var pos: Vector2 = tree["pos"]
		var tree_h: float = tree["tree_h"]
		var trunk_h: float = tree["trunk_h"]
 
		var trunk_center = pos + Vector2(
			0,
			tree_h * 0.15 + trunk_h / 2.0
		)

		var safe_distance = agent_radius + 6.0

		if local_position.distance_squared_to(trunk_center) < safe_distance * safe_distance:
			return true

	return false


func setup_navigation() -> void:
	var grid_width = int(WORLD_SIZE.x / PATH_CELL_SIZE)
	var grid_height = int(WORLD_SIZE.y / PATH_CELL_SIZE)

	navigation_grid.region = Rect2i(
		0, 0, grid_width, grid_height
	)

	navigation_grid.cell_size = Vector2(
		PATH_CELL_SIZE, PATH_CELL_SIZE
	)

	navigation_grid.offset = Vector2(
		PATH_CELL_SIZE / 2.0,
		PATH_CELL_SIZE / 2.0
	)

	navigation_grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER

	navigation_grid.update()

	for x in range(grid_width):
		for y in range(grid_height):
			var cell_id = Vector2i(x, y)

			var cell_position = navigation_grid.get_point_position(
				cell_id
			)

			var near_edge = (
				cell_position.x < 20.0
				or cell_position.y < 20.0
				or cell_position.x > WORLD_SIZE.x - 20.0
				or cell_position.y > WORLD_SIZE.y - 20.0
			)

			if near_edge or is_blocked(
				to_global(cell_position),
				PATH_AGENT_RADIUS
			):
				navigation_grid.set_point_solid(cell_id, true)

	print("Navigation grid ready!")


func get_cell_id(world_position: Vector2) -> Vector2i:
	var local_position = to_local(world_position)

	return Vector2i(
		floori(local_position.x / PATH_CELL_SIZE),
		floori(local_position.y / PATH_CELL_SIZE)
	)


func find_path(start: Vector2, destination: Vector2) -> PackedVector2Array:
	var start_id = get_cell_id(start)
	var end_id = get_cell_id(destination)

	if not navigation_grid.is_in_boundsv(start_id):
		return PackedVector2Array()

	if not navigation_grid.is_in_boundsv(end_id):
		return PackedVector2Array()

	if navigation_grid.is_point_solid(start_id):
		return PackedVector2Array()

	if navigation_grid.is_point_solid(end_id):
		return PackedVector2Array()

	var local_path = navigation_grid.get_point_path(
		start_id, end_id
	)

	var world_path = PackedVector2Array()

	for point in local_path:
		world_path.append(to_global(point))

	return smooth_path(start, world_path)


func is_segment_clear(start: Vector2, end: Vector2) -> bool:
	var local_start = to_local(start)
	var local_end = to_local(end)

	for tree in trees:
		var pos: Vector2 = tree["pos"]
		var tree_h: float = tree["tree_h"]
		var trunk_h: float = tree["trunk_h"]

		var trunk_center = pos + Vector2(
			0,
			tree_h * 0.15 + trunk_h / 2.0
		)

		var closest_point = Geometry2D.get_closest_point_to_segment(
			trunk_center,
			local_start,
			local_end
		)

		var safe_distance = 12.0 + 6.0

		if closest_point.distance_to(trunk_center) < safe_distance:
			return false

	return true


func smooth_path(start: Vector2, path: PackedVector2Array) -> PackedVector2Array:
	var smoothed = PackedVector2Array()

	var current = start
	var index = 0

	while index < path.size():
		var next_index = path.size() - 1

		while next_index >= index:
			if is_segment_clear(current, path[next_index]):
				break

			next_index -= 1

		if next_index < index:
			return PackedVector2Array()

		smoothed.append(path[next_index])

		current = path[next_index]
		index = next_index + 1

	return smoothed
