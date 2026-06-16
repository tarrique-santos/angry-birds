extends Node2D

@onready var slingshot = $Slingshot
@onready var bird = $Birds/Red

func _ready():

	bird.global_position = slingshot.launch_position.global_position
	bird.start_position = bird.global_position
