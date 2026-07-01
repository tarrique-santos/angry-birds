extends RigidBody2D  # 👈 Invertido: extends SEMPRE na linha 1
class_name Bird      # 👈 class_name SEMPRE na linha 2

signal bird_dragged(current_global_pos: Vector2)
signal bird_launched

@export var max_drag_distance: float = 120.0
@export var launch_force: float = 10.0
@export var damage: float = 100.0

# 1. ARQUIVOS DE ÁUDIO: Altere os caminhos abaixo para as suas pastas reais
var som_grito_arquivo = preload("res://sounds/voando.mp3")
var som_estilingue_arquivo = preload("res://sounds/estilingue.mp3")

# Variável para podermos controlar o áudio do estilingue (dar play e stop)
var estilingue_player: AudioStreamPlayer = null
var sling_position: Vector2 = Vector2.ZERO

var is_dragging := false
var has_been_launched := false
var ability_used := false

func _ready():
	sling_position = global_position
	freeze = true
	body_entered.connect(_on_body_entered)
	
	# 2. CONFIGURA O SOM DO ESTILINGUE: Criamos ele aqui no início
	estilingue_player = AudioStreamPlayer.new()
	estilingue_player.stream = som_estilingue_arquivo
	estilingue_player.volume_db = -6.0
	add_child(estilingue_player)

func _process(_delta):
	if is_dragging:
		var mouse_pos = get_global_mouse_position()
		var drag_vector = mouse_pos - sling_position

		if drag_vector.length() > max_drag_distance:
			drag_vector = drag_vector.normalized() * max_drag_distance

		global_position = sling_position + drag_vector
		bird_dragged.emit(global_position)

func is_mouse_inside_bird() -> bool:
	var mouse_pos = get_global_mouse_position()
	return global_position.distance_to(mouse_pos) < 30.0

func _input(event):
	if has_been_launched:
		return

	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed and is_mouse_inside_bird():
			is_dragging = true
			
			# 3. TOCA O SOM DO ESTILINGUE: Começou a arrastar, o som toca
			if estilingue_player and not estilingue_player.playing:
				estilingue_player.play()

		elif !event.pressed and is_dragging:
			is_dragging = false
			
			# 4. PARA O SOM DO ESTILINGUE: Soltou o mouse, o barulho de esticar para
			if estilingue_player and estilingue_player.playing:
				estilingue_player.stop()
				
			launch_bird()

func launch_bird():
	has_been_launched = true
	freeze = false

	# 5. TOCA O GRITO: No exato milissegundo em que o pássaro é lançado!
	tocar_som_grito()

	var launch_vector = sling_position - global_position
	var impulse = launch_vector * launch_force

	apply_central_impulse(impulse)
	bird_launched.emit()

# FUNÇÃO AUXILIAR PARA O GRITO
func tocar_som_grito():
	var grito_player = AudioStreamPlayer.new()
	grito_player.stream = som_grito_arquivo
	grito_player.volume_db = -3.0 # Um pouco mais alto para dar impacto
	add_child(grito_player)
	grito_player.play()
	
	# Se auto-deleta quando o grito terminar para não acumular nós na memória
	grito_player.finished.connect(grito_player.queue_free)

func use_ability():
	pass

func _on_body_entered(body):
	# 🎯 SOLUÇÃO BLINDADA: Checa pelo grupo "porcos" e se ele tem a função de tomar dano
	if body.is_in_group("porcos") and body.has_method("receber_dano"):
		var impact_damage = 1000
		print("Atingiu um porco!")
		body.receber_dano(impact_damage)
