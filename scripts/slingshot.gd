extends Node2D

@onready var left_hook = $LeftHook
@onready var right_hook = $RightHook
@onready var left_line = $LeftLine
@onready var right_line = $RightLine

func _ready():
	# Inicializa as linhas com 2 pontos cada (ponto inicial e ponto final)
	left_line.points = [Vector2.ZERO, Vector2.ZERO]
	right_line.points = [Vector2.ZERO, Vector2.ZERO]
	reset_rubber_bands()

# Função para desenhar os elásticos puxados até a posição do pássaro
func update_rubber_bands(bird_global_pos: Vector2):
	# O Line2D trabalha com coordenadas LOCAIS. 
	# Convertemos as posições globais dos ganchos e do pássaro para locais.
	
	# Elástico Esquerdo
	left_line.set_point_position(0, to_local(left_hook.global_position))
	left_line.set_point_position(1, to_local(bird_global_pos))
	
	# Elástico Direito
	right_line.set_point_position(0, to_local(right_hook.global_position))
	right_line.set_point_position(1, to_local(bird_global_pos))
	
	# Garante que fiquem visíveis enquanto puxa
	left_line.visible = true
	right_line.visible = true

# Função para esconder ou resetar os elásticos quando o pássaro for lançado
func reset_rubber_bands():
	left_line.visible = false
	right_line.visible = false
	# Se quiser que eles fiquem visíveis em repouso (conectando o gancho esquerdo ao direito):
	# left_line.set_point_position(1, to_local(right_hook.global_position))
