class_name Pig
extends RigidBody2D

@export var vida := 50.0
@export var impacto_minimo := 15.0
@export var pontos_ao_morrer := 100 # Quantidade de pontos que o porco vale

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	var velocidade_relativa = linear_velocity.length()

	if body is RigidBody2D:
		velocidade_relativa += body.linear_velocity.length()

	print("Impacto no porco:", velocidade_relativa)

	if velocidade_relativa > impacto_minimo:
		receber_dano(velocidade_relativa)

func receber_dano(dano):
	vida -= dano
	print("Vida do porco:", vida)

	if vida <= 0:
		destruir_porco()

func destruir_porco():
	print("PORCO MORREU")
	
	if ScoreManager.has_method("add_score"):
		ScoreManager.add_score(pontos_ao_morrer, global_position)
		
	else:
		print("Aviso: A função 'add_score' não foi encontrada no Autoload.")

	queue_free()
