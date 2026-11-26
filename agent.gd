
class_name Agent
extends Node2D


const AGENT_RADIUS: float = 12.0
@onready var forest = get_parent().get_node("Forest")


enum State {
	IDLE,
	MOVING
}

var speed: float = 60.0
var target_position: Vector2

var state: State = State.IDLE
var idle_duration: float = 1.5
var idle_time_left: float = 0.0

var current_path: PackedVector2Array = PackedVector2Array()
var path_index: int = 0


func _ready() -> void:
	print(name, " is awake!")
	enter_idle()


func _process(delta: float) -> void:
	match state:
		State.IDLE:
			idle_time_left -= delta

			if idle_time_left <= 0.0:
				if choose_new_target():
					state = State.MOVING
					print(name, " is MOVING")
				else:
					idle_time_left = idle_duration

		State.MOVING:
			var waypoint = current_path[path_index]

			var next_position = global_position.move_toward(
				waypoint,
				speed * delta
			)

			if forest.is_blocked(next_position, AGENT_RADIUS):
				print(name, " path blocked!")
				enter_idle()

			else:
				global_position = next_position

				if global_position == waypoint:
					path_index += 1

					if path_index >= current_path.size():
						on_destination_reached()
						enter_idle()


func enter_idle() -> void:
	state = State.IDLE
	idle_time_left = idle_duration
	print(name, " is IDLE")


func choose_new_target() -> bool:
	for attempt in range(50):
		var candidate = Vector2(
			randf_range(40.0, 1112.0),
			randf_range(40.0, 608.0)
		)

		if set_destination(candidate):
			print(
				name,
				" found path with ",
				current_path.size(),
                " waypoints."
			)

			return true

	return false


func set_destination(destination: Vector2) -> bool:
	var new_path: PackedVector2Array = forest.find_path(
		global_position,
		destination
	)

	if new_path.is_empty():
		return false

	current_path = new_path
	path_index = 0
	target_position = new_path[new_path.size() - 1]

	return true


func on_destination_reached() -> void:
	pass
