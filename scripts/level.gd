extends Node2D

@export var sling: Node2D 

@export_category("Configuração da Fase")
@export var level_id: String = "level_1"         # ID desta fase
@export var next_level_id: String = "level_2"    # ID da próxima fase
@export var level_birds: Array[PackedScene] = []
@export var default_bird_texture: Texture2D

# 🚨 ADICIONE ESSA LINHA AQUI NO TOPO:
@export var pop_up_ui: Control # Permite que a fase encontre o PopUp

@onready var bird_icon_scene = preload("res://scenes/BirdIcon.tscn")
@onready var bird_list = %BirdList

var bird_queue: Array = []
var current_bird: RigidBody2D = null
var porcos_restantes : int = 0

func _ready():
	ScoreManager.zerar_score()
	# 🎯 Define a quantidade exata de porcos por fase baseado no level_id
	if level_id == "level_1":
		porcos_restantes = 3
	elif level_id == "level_2":
		porcos_restantes = 3 
	elif level_id == "level_3":
		porcos_restantes = 4
	else:
		porcos_restantes = 1 
		
	print("Fase iniciada: ", level_id, " | Alvos necessários: ", porcos_restantes)

	if not level_birds.is_empty():
		bird_queue = level_birds.duplicate() # Copia os pássaros configurados para a fila ativa
		update_birds_gui()                    # Desenha os ícones na interface
		spawn_next_bird()                     # Spawna o primeiríssimo pássaro
	else:
		print("⚠️ AVISO: Você esqueceu de adicionar os pássaros no Inspector desta fase!")

func registrar_morte_porco():
	# Trava para evitar cliques ou detecções duplicadas no mesmo milissegundo
	if porcos_restantes <= 0:
		return
		
	porcos_restantes -= 1
	print("Um porco foi destruído! Restam: ", porcos_restantes)
	
	# 🏆 SÓ VAI CHAMAR SE REALMENTE ZERAR:
	if porcos_restantes == 0:
		vencer_fase()
func vencer_fase():
	print("🏆 VITÓRIA FINAL! TODOS OS PORCOS FORAM DESTRUÍDOS!")
	
	# 🛠️ CORREÇÃO: Pegando a variável certa (.score)
	var pontuacao_final = ScoreManager.score
		
	# 🏆 Conecta com o Autoload passando o ID desta fase e pega o recorde atualizado
	var melhor_recorde = ScoreManager.atualizar_e_pegar_recorde(level_id, pontuacao_final)
	ScoreManager.score = 0
	# Salva no seu gerenciador de save geral
	GameManager.salvar_vitoria(level_id, pontuacao_final, next_level_id)
	
	var numero_da_fase = int(level_id.replace("level_", "")) 
	
	# 📦 Cria o pacote de dados enviando o RECORDE DE VERDADE
	var dados_resultado = {
		"score": pontuacao_final,
		"record": melhor_recorde, # 🎯 Agora passa o recorde real da fase!
		"vitoria": true,
		"fase": numero_da_fase,
		"next_level_id": next_level_id
	}
	
	# Envia o pacote para o popUp
	if pop_up_ui:
		pop_up_ui.mostrar_resultado(dados_resultado)
	
	ScoreManager.score = 0

func perder_fase():
	print("❌ DERROTA! Os porcos venceram desta vez.")
	
	# 🛠️ CORREÇÃO: Pegando a variável certa (.score)
	var pontuacao_atual = ScoreManager.score

	# Na derrota, apenas pegamos o recorde que já existia sem tentar superar ele
	var melhor_recorde = ScoreManager.recordes.get(level_id, 0)

	var numero_da_fase = int(level_id.replace("level_", "")) 

	# 📦 Cria o pacote de dados para a derrota
	var dados_resultado = {
		"score": pontuacao_atual,
		"record": melhor_recorde, 
		"vitoria": false,
		"fase": numero_da_fase, 
		"next_level_id": next_level_id
	}
	
	ScoreManager.score = 0
	# Envia o pacote para o popUp
	if pop_up_ui:
		pop_up_ui.mostrar_resultado(dados_resultado)
func spawn_next_bird():
	if bird_queue.is_empty():
		print("Fim de Jogo! Acabaram os pássaros.")
		
		# 🚨 Se a fila acabou e ainda existem porcos, o jogador perdeu:
		if porcos_restantes > 0:
			perder_fase() # 👈 A chamada aqui já está perfeita!
		return # Para a execução da função para não tentar spawnar nada
		
	# 2. Se a fila NÃO estava vazia, o jogo continua normalmente abaixo:
	var spawn_node = sling.get_node_or_null("SpawnPoint")
	if spawn_node == null: return
	
	var next_bird_scene = bird_queue.pop_front()
	update_birds_gui()
	
	current_bird = next_bird_scene.instantiate()
	add_child(current_bird)
	
	current_bird.global_position = spawn_node.global_position
	current_bird.sling_position = spawn_node.global_position
	
	current_bird.bird_dragged.connect(sling.update_rubber_bands)
	current_bird.bird_launched.connect(sling.reset_rubber_bands)
	current_bird.bird_launched.connect(_on_bird_dispatched)

func _on_bird_dispatched():
	var old_bird = current_bird
	
	# Espera os 4 segundos normais de tempo de vida do pássaro
	await get_tree().create_timer(4.0).timeout
	
	if is_instance_valid(old_bird):
		# 1. TRAVA DA FÍSICA: Congela o pássaro para ele não ficar rolando ou 
		# empurrando objetos enquanto faz a animação de sumir
		old_bird.freeze = true
		
		# 2. CRIA O TWEEN DE TRANSIÇÃO
		var tween = create_tween()
		
		# Dizemos para o Tween rodar as duas animações abaixo AO MESMO TEMPO
		tween.set_parallel(true)
		
		# Animação A: Faz o pássaro ficar totalmente transparente em 0.4 segundos
		tween.tween_property(old_bird, "modulate:a", 0.0, 0.4)
		
		# Animação B: Faz o pássaro encolher até sumir (escala vira 0) com um efeito suave
		tween.tween_property(old_bird, "scale", Vector2.ZERO, 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		
		# 3. ESPERA A TRANSIÇÃO ACABAR
		await tween.finished
		
		# 4. DELETA DE VEZ: Só tira da memória depois que o visual sumiu
		if is_instance_valid(old_bird):
			old_bird.queue_free()
		
	# Spawna o próximo pássaro no estilingue
	spawn_next_bird()
	
func update_birds_gui():
	# 1. Limpa os ícones antigos para não duplicar
	for child in bird_list.get_children():
		child.queue_free()
		
	# Se não houver mais ninguém na fila, não desenha nada
	if bird_queue.is_empty():
		return
		
	# 2. Como todos na lista são iguais por enquanto, contamos quantos têm
	var count = bird_queue.size()
	
	# 3. Cria o ícone visualmente na tela
	var icon_instance = bird_icon_scene.instantiate()
	bird_list.add_child(icon_instance)
	
	# Passa a textura do passarinho e a quantidade restante na fila
	icon_instance.set_bird_data(default_bird_texture, count)


func _on_voltar_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/screens/LevelSelect.tscn")
	pass # Replace with function body.
