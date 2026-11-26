
extends Agent

enum Task {
	EXPLORING,
	FETCHING_BRICK,
	DELIVERING_BRICK
}

var current_task: Task = Task.EXPLORING

const VISION_RADIUS := 100.0

@onready var world = get_parent()


func _draw() -> void:
	draw_rect(
		Rect2(-13, -13, 26, 26),
		Color("#D95751")
	)


func choose_new_target() -> bool:

	# Priority 1: Deliver a brick already collected.
	if world.is_carrying_brick(self):
		current_task = Task.DELIVERING_BRICK

		return set_destination(
			world.temple_site.global_position
		)

	# Priority 2: Collect a nearby brick.
	var visible_brick: Node2D = world.get_visible_brick(
		self,
		VISION_RADIUS
	)

	if visible_brick != null:
		if set_destination(visible_brick.global_position):
			current_task = Task.FETCHING_BRICK
			return true

	# Priority 3: Explore the world.
	current_task = Task.EXPLORING

	return super.choose_new_target()


func on_destination_reached() -> void:
	match current_task:

		Task.FETCHING_BRICK:
			world.try_pick_up_brick(self)

		Task.DELIVERING_BRICK:
			world.try_build(self)
