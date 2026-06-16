class_name Bird
extends RigidBody2D

var launched = false
var dragging = false

@export var max_distance := 150.0
@export var launch_power := 10.0

var start_position: Vector2

func _ready():
	freeze = true
	start_position = global_position

func launch(force: Vector2):
	freeze = false
	apply_impulse(force)
	launched = true

func use_ability():
	pass

func _physics_process(delta):
	if dragging:
		var mouse_pos = get_global_mouse_position()

		var offset = mouse_pos - start_position

		if offset.length() > max_distance:
			offset = offset.normalized() * max_distance

		global_position = start_position + offset

func _input_event(viewport, event, shape_idx):
	if launched:
		return

	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			dragging = event.pressed

func _unhandled_input(event):
	if dragging and event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and !event.pressed:

			dragging = false

			var force = (start_position - global_position) * launch_power

			launch(force)
