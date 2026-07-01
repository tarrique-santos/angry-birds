extends RigidBody2D

@export var vida := 20.0
@export var impacto_minimo := 150.0   # Evita que o porco morra com micro-tremores
@export var multiplicador_dano := 0.1 # Suaviza a velocidade alta em dano real
@export var pontos_ao_morrer := 100   # Porcos geralmente dão mais pontos que blocos

# CARREGA O SOM: Ajuste o caminho para a sua pasta de áudio real
var som_morte_porco = preload("res://sounds/colidindo.mp3") 

func _ready():
	# Garanta que o Contact Monitor está ativo e Max Contacts Reported > 0 no Inspector!
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	# Pega a velocidade do outro corpo (se ele for um objeto físico)
	var velocidade_outro := Vector2.ZERO
	if body is RigidBody2D:
		velocidade_outro = body.linear_velocity
		
	# Calcula a velocidade relativa real do impacto (Vetor A - Vetor B)
	var velocidade_impacto = (linear_velocity - velocidade_outro).length()
	
	# Opcional: Se quiser debugar a força das batidas nos porcos, descomente a linha abaixo
	# print("Impacto no porco: ", velocidade_impacto)

	# Se a pancada passou do limite mínimo, aplica o dano balanceado
	if velocidade_impacto > impacto_minimo:
		var dano_final = velocidade_impacto * multiplicador_dano
		receber_dano(dano_final)

func receber_dano(dano):
	vida -= dano
	if vida <= 0:
		morrer()

func morrer():
	
	
	# 1. AVISO IMEDIATO AO CONTADOR DA FASE: Subtrai 1 da lista de porcos
	if get_tree().current_scene.has_method("registrar_morte_porco"):
		get_tree().current_scene.registrar_morte_porco()

	# 2. SISTEMA DE SCORE: Envia a pontuação para o seu ScoreManager global
	if ScoreManager.has_method("add_score"):
		ScoreManager.add_score(pontos_ao_morrer, global_position)

	# 3. ÁUDIO FANTASMA: Toca o som de morte sem ser interrompido pelo queue_free
	var audio_player = AudioStreamPlayer.new()
	audio_player.stream = som_morte_porco
	audio_player.volume_db = -4.0 # Som padrão equilibrado
	
	get_tree().current_scene.add_child(audio_player)
	audio_player.play()
	audio_player.finished.connect(audio_player.queue_free)

	# 4. DELETA O PORCO DA CENA
	queue_free()
