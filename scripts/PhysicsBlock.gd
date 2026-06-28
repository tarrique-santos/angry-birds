extends RigidBody2D

@export var vida := 40.0
@export var impacto_minimo := 25.0
@export var pontos_ao_morrer := 25 # Madeira geralmente dá menos pontos que o porco

# 1. CARREGA O SOM: Mude o caminho abaixo para a sua pasta de áudio real
var som_quebra_madeira = preload("res://sounds/madeiraQuebrando.mp3") 

func _ready():
	# Garanta que o Contact Monitor está ativo no Inspector deste bloco!
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	var velocidade_relativa = linear_velocity.length()

	if body is RigidBody2D:
		velocidade_relativa += body.linear_velocity.length()

	# Se a pancada foi forte o suficiente, dá dano na madeira
	if velocidade_relativa > impacto_minimo:
		receber_dano(velocidade_relativa)

func receber_dano(dano):
	vida -= dano
	
	if vida <= 0:
		destruir_bloco()

func destruir_bloco():
	print("MADEIRA QUEBROU")

	# 2. CRIA O ÁUDIO FANTASMA: Roda em tempo de execução
	var audio_player = AudioStreamPlayer.new()
	audio_player.stream = som_quebra_madeira
	audio_player.volume_db = -8.0 # Um pouco mais baixo que o porco para equilibrar o som do jogo
	
	# 3. ADICIONA NA CENA: Coloca na raiz para não sumir com o queue_free do bloco
	get_tree().current_scene.add_child(audio_player)
	
	# 4. TOCA E AGENDA A AUTO-DESTRUIÇÃO DO SOM
	audio_player.play()
	audio_player.finished.connect(audio_player.queue_free)

	# 5. ATUALIZA O SCORE MANAGER: Dá pontos por destruir o cenário
	if ScoreManager.has_method("add_score"):
		ScoreManager.add_score(pontos_ao_morrer, global_position)

	# Some com o bloco de madeira do jogo
	queue_free()
