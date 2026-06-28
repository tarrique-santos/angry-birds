extends Node

# 1. O SINAL QUE FALTAVA: Ele vai carregar o valor do score atualizado para quem quiser ouvir
signal score_updated(new_score: int)

var score := 0
var popup_scene: PackedScene = preload("res://scenes/ScorePopUp.tscn")

func add_score(points: int, pos: Vector2):
	score += points
	print("Pontuação total no terminal:", score)
	
	# Avisa a interface fixa para atualizar o Label do topo da tela
	score_updated.emit(score)

	if popup_scene:
		var popup = popup_scene.instantiate()
		
		# Sempre adiciona direto na fase (no mundo 2D)
		var current_scene = get_tree().current_scene
		current_scene.add_child(popup)
		
		# Como está no mundo, a posição é EXATAMENTE a posição do porco
		popup.global_position = pos
		
		# Força o pop-up a ficar na frente de qualquer bloco ou porco
		popup.z_index = 100 

		if popup.has_method("show_score"):
			popup.show_score(points)
