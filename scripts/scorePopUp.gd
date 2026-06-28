extends Node2D

@onready var label = $Label

func show_score(points: int):
	# Segurança: Se o nó Label ainda não carregou na memória, espera ele ficar pronto
	if not is_node_ready():
		await ready
		
	if label:
		label.text = str(points)
	else:
		print("Erro Crítico: O nó filho chamado 'Label' não foi encontrado no PopUp!")

	# Reseta a opacidade para garantir que apareça
	modulate.a = 1.0 
	
	var tween = create_tween()
	
	# Animação de subir e sumir
	tween.tween_property(self, "position:y", position.y - 80, 1.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_interval(1.0)
	tween.tween_property(self, "modulate:a", 0.0, 0.5)
	
	await tween.finished
	queue_free()
