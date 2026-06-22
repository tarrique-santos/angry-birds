extends Node

var score := 0
var popup_scene: PackedScene = preload("res://scenes/ScorePopUp.tscn")

func add_score(points: int, pos: Vector2):
	score += points
	print("Pontuação total no terminal:", score)

	if popup_scene:
		var popup = popup_scene.instantiate()
		
		# Tenta encontrar um nó CanvasLayer na cena para desenhar na tela principal
		var current_scene = get_tree().current_scene
		var interface_layer = current_scene.get_node_or_null("CanvasLayer")
		
		if interface_layer:
			interface_layer.add_child(popup)
			# Se colocamos num CanvasLayer, precisamos converter a posição do mundo do porco para a tela
			popup.global_position = current_scene.get_viewport().get_camera_2d().get_screen_transform() * pos
		else:
			# Se não tiver CanvasLayer, joga na raiz mas força o Z-Index alto
			current_scene.add_child(popup)
			popup.global_position = pos
			if popup.has_method("set_z_index"):
				popup.z_index = 100 # Força ir para a frente de tudo

		popup.show_score(points)
