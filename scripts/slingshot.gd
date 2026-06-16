extends Node2D

@onready var launch_position = $LaunchPosition
@onready var line = $Line2D

@export var bird : Bird

func _process(delta):

	if bird.dragging:

		line.clear_points()
		line.add_point(Vector2.ZERO)
		line.add_point(to_local(bird.global_position))

	else:

		line.clear_points()
