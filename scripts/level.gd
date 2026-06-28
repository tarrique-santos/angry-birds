extends Node2D

@export var sling: Node2D 

# Arraste a cena do seu passarinho padrão aqui (ex: Red)
@export var default_bird_scene: PackedScene 
# Arraste a imagem/sprite do passarinho para aparecer na UI
@export var default_bird_texture: Texture2D 

# Carrega a cena do ícone que criamos no Passo 2
@onready var bird_icon_scene = preload("res://scenes/BirdIcon.tscn")
@onready var bird_list = %BirdList

# FILA DE PÁSSAROS: Define quantos e quais pássaros começam na fase
var bird_queue: Array = []
var current_bird: RigidBody2D = null

func _ready():
	# Inicializa a fila com 3 pássaros (você pode colocar tipos diferentes aqui no futuro)
	bird_queue = [default_bird_scene, default_bird_scene, default_bird_scene]
	
	update_birds_gui()
	spawn_next_bird()

func spawn_next_bird():
	# Se a fila estiver vazia, acabou o jogo
	if bird_queue.is_empty():
		print("Fim de Jogo! Acabaram os pássaros.")
		return
		
	var spawn_node = sling.get_node_or_null("SpawnPoint")
	if spawn_node == null: return
	
	# Pega o PRIMEIRO pássaro da fila e remove ele da lista (.pop_front)
	var next_bird_scene = bird_queue.pop_front()
	
	# Atualiza a interface visual já que um pássaro saiu da fila
	update_birds_gui()
	
	# Instancia o pássaro no estilingue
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
