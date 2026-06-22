class_name Bird
extends RigidBody2D

signal bird_dragged(current_global_pos: Vector2)
signal bird_launched

@export var max_drag_distance: float = 120.0
@export var launch_force: float = 8.0
@export var damage: float = 100.0

var sling_position: Vector2
var is_dragging := false
var has_been_launched := false
var ability_used := false

func _ready():
	sling_position = global_position
	freeze = true

	body_entered.connect(_on_body_entered)

func _process(_delta):

	if is_dragging:
		var mouse_pos = get_global_mouse_position()
		var drag_vector = mouse_pos - sling_position

		if drag_vector.length() > max_drag_distance:
			drag_vector = drag_vector.normalized() * max_drag_distance

		global_position = sling_position + drag_vector

		bird_dragged.emit(global_position)

func is_mouse_inside_bird() -> bool:
	var mouse_pos = get_global_mouse_position()
	return global_position.distance_to(mouse_pos) < 30.0

func _input(event):

	if has_been_launched:
		return

	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:

		if event.pressed and is_mouse_inside_bird():
			is_dragging = true

		elif !event.pressed and is_dragging:
			is_dragging = false
			launch_bird()

func launch_bird():

	has_been_launched = true

	freeze = false

	var launch_vector = sling_position - global_position
	var impulse = launch_vector * launch_force

	apply_central_impulse(impulse)

	bird_launched.emit()

func use_ability():
	pass

func _on_body_entered(body):
	print("O PÁSSARO BATEU EM ALGO: ", body.name) # <-- Esse print PRECISA aparecer no Output!

	if body is Pig:
		var impact_damage = 1000
		print("Atingiu um porco de verdade! Dando dano...")
		body.receber_dano(impact_damage)
