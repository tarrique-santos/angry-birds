extends RigidBody2D

# Quantos pontos de impacto o bloco aguenta antes de quebrar
@export var vida: float = 50.0

# Limiar de força: impactos abaixo disso são ignorados (evita que o bloco quebre sozinho ao brotar na fase)
@export var impacto_minimo: float = 15.0

func _ready():
	# Conecta o sinal nativo de colisão do Godot à nossa função
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node):
	# Calculamos a força do impacto baseada na velocidade linear do bloco e do que bateu nele
	var velocidade_relativa = linear_velocity.length()
	
	if body is RigidBody2D:
		velocidade_relativa += body.linear_velocity.length()
		
	# Se o impacto for forte o suficiente, causa dano ao bloco
	if velocidade_relativa > impacto_minimo:
		receber_dano(velocidade_relativa)

func receber_dano(quantidade: float):
	vida -= quantidade # <-- Corrigido aqui de "quantity" para "quantidade"
	print("Bloco sofreu impacto! Vida restante: ", vida)
	
	# Aqui você pode mudar o frame do Sprite para mostrar a madeira rachada!
	
	if vida <= 0:
		destruir_bloco()
		
func destruir_bloco():

	print("Bloco destruído!")

	ScoreManager.add_score(500, global_position)

	queue_free()
