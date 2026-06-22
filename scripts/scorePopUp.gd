extends Node2D

@onready var label = $Label

func show_score(points: int):
	label.text = str(points)
	
	# Garante que o nó comece totalmente visível
	modulate.a = 1.0 
	
	# Cria a animação suave (Tween)
	var tween = create_tween()
	
	# 1. Faz o texto subir 80 pixels ao longo de 1.2 segundos
	tween.tween_property(self, "position:y", position.y - 80, 1.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)	
	# 2. NOVA LOGÍSTICA: Faz o texto esperar 1.0 segundo parado na tela antes de sumir
	tween.tween_interval(1.0)
	
	# 3. Faz o texto desaparecer (fade out) em 0.5 segundos
	tween.tween_property(self, "modulate:a", 0.0, 0.5)
	
	# Espera o Tween inteiro acabar antes de deletar o nó
	await tween.finished
	queue_free()
