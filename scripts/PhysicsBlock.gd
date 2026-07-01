extends RigidBody2D

var cena_particula = preload("res://scenes/objects/estilhas_madeira.tscn")

# 💡 Configurações de física e vida ajustáveis no Inspector
@export var vida := 40.0
@export var impacto_minimo := 150.0   # Só toma dano se for uma pancada real
@export var multiplicador_dano := 0.1 # Transforma velocidade alta em dano equilibrado
@export var pontos_ao_morrer := 25 

# 🎵 Carrega o som de destruição de madeira
var som_quebra_madeira = preload("res://sounds/madeiraQuebrando.mp3") 

func _ready():
	# 🔗 Conecta o sinal de colisão
	body_entered.connect(_on_body_entered)
	
	# 🏗️ Configurações anti-escorregão
	mass = 0.5          
	linear_damp = 2.0   
	angular_damp = 2.0  
	
	# 🧊 Configura o material de física
	if physics_material_override == null:
		physics_material_override = PhysicsMaterial.new()
	physics_material_override.friction = 1.0 
	
	# 💤 SISTEMA DE SONO FORCE-START:
	can_sleep = true  # Permite que ele durma durante o jogo
	sleeping = true   # 👈 A MÁGICA AQUI! Faz o bloco já NASCER dormindo


func _on_body_entered(body):
	# Pega a velocidade do outro corpo (se ele for um objeto físico)
	var velocidade_outro := Vector2.ZERO
	if body is RigidBody2D:
		velocidade_outro = body.linear_velocity
		
	# 💥 Calcula a velocidade real do impacto entre os dois objetos (Vetor A - Vetor B)
	var velocidade_impacto = (linear_velocity - velocidade_outro).length()

	# 🎯 Se a pancada passou do limite mínimo, aplica o dano balanceado
	if velocidade_impacto > impacto_minimo:
		var dano_final = velocidade_impacto * multiplicador_dano
		receber_dano(dano_final)


func receber_dano(dano):
	vida -= dano
	if vida <= 0:
		destruir_bloco()


func destruir_bloco():
	print("MADEIRA QUEBROU")

	# 2. INSTANCIA A PARTÍCULA NO MUNDO
	if cena_particula:
		var particula = cena_particula.instantiate()
		get_tree().current_scene.add_child(particula)
		
		# Coloca a explosão exatamente onde o bloco estava
		particula.global_position = global_position
		
		# Ativa as partículas para elas explodirem
		particula.emitting = true
		
		# Remove a partícula do jogo sozinho assim que a explosão acabar (evita lag)
		particula.finished.connect(particula.queue_free)

	# 🔊 Código do seu som que você já tinha:
	var audio_player = AudioStreamPlayer.new()
	audio_player.stream = som_quebra_madeira
	audio_player.volume_db = -8.0 
	get_tree().current_scene.add_child(audio_player)
	audio_player.play()
	audio_player.finished.connect(audio_player.queue_free)

	if ScoreManager.has_method("add_score"):
		ScoreManager.add_score(pontos_ao_morrer, global_position)

	# Some com o bloco de madeira
	queue_free()
