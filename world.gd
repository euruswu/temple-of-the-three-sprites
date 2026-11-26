
extends Node2D

@onready var brick: Node2D = $Brick
@onready var temple_site = $TempleSite

const INTERACTION_RADIUS := 20.0


func get_visible_brick(
	observer: Node2D,
	vision_radius: float
) -> Node2D:

	if not is_instance_valid(brick):
		return null

	if brick.is_queued_for_deletion():
		return null

	# Only bricks lying in the world can be discovered.
	if brick.get_parent() != self:
		return null

	if observer.global_position.distance_to(
		brick.global_position
	) <= vision_radius:
		return brick

	return null


func try_pick_up_brick(actor: Node2D) -> bool:
	if get_visible_brick(actor, INTERACTION_RADIUS) == null:
		return false

	brick.reparent(actor, false)
	brick.position = Vector2(0, -23)

	print(actor.name, " picked up a brick.")
	return true


func is_carrying_brick(actor: Node2D) -> bool:
	if not is_instance_valid(brick):
		return false

	if brick.is_queued_for_deletion():
		return false

	return brick.get_parent() == actor


func try_build(actor: Node2D) -> bool:
	if not is_carrying_brick(actor):
		return false

	if actor.global_position.distance_to(
		temple_site.global_position
	) > INTERACTION_RADIUS:
		return false

	brick.queue_free()
	temple_site.add_brick()

	print(actor.name, " added a brick to the temple.")
	return true
