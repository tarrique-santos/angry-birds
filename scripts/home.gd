extends Control
@onready var jogar = $Container/VBoxContainer/jogar
@onready var sair = $Container/VBoxContainer/sair

func _ready():
	jogar.pressed.connect(ir_para_select)
	sair.pressed.connect(_on_sair_pressed)

func _on_sair_pressed():
	get_tree().quit()

func ir_para_select():
	get_tree().change_scene_to_file("res://scenes/screens/LevelSelect.tscn")
