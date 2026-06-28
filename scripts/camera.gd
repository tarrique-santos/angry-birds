extends Camera2D

enum State { SLINGSHOT, FOLLOW, MANUAL }
var current_state = State.SLINGSHOT

@export_category("Configurações de Alvo")
@export var smooth_speed: float = 4.0
@export var lead_factor: float = 0.15 # Espia à frente do pássaro

@export_category("Limites do Cenário")
@export var limit_left_pos: float = 0.0
@export var limit_right_pos: float = 3000.0
@export var limit_top_pos: float = -600.0
@export var limit_bottom_pos: float = 648.0

var target: Node2D = null
var sling_position: Vector2
var camera_starting_x: float # Guardará a posição X exata de onde o jogo começou
var drag_start: Vector2
var is_dragging := false

func _ready():
	# Guarda a posição de início
	sling_position = global_position
	camera_starting_x = global_position.x

func _process(delta):
	var target_pos = global_position

	match current_state:
		State.SLINGSHOT:
			# No estilingue, força a câmera a voltar para o X e Y iniciais
			target_pos = sling_position
			global_position = global_position.lerp(target_pos, smooth_speed * delta)
			
		State.FOLLOW:
			if is_instance_valid(target):
				target_pos = target.global_position
				
				# Segue o pássaro em X e Y (com avanço em X baseado na velocidade)
				if target is RigidBody2D:
					target_pos.x += target.linear_velocity.x * lead_factor
				
				global_position = global_position.lerp(target_pos, smooth_speed * delta)
			else:
				current_state = State.MANUAL

		State.MANUAL:
			# No modo manual, a altura (Y) fica rigidamente travada no estilingue
			global_position.y = sling_position.y

	# 🛠️ CÁLCULO DE TRAVAS DAS BORDAS
	var half_screen_width = (get_viewport_rect().size.x / 2) * (1.0 / zoom.x)
	var half_screen_height = (get_viewport_rect().size.y / 2) * (1.0 / zoom.y)

	# SEGREDO DO CLÁSSICO: O menor X possível será onde a câmera nasceu no jogo.
	# Isso impede que a tela vá para a esquerda do ponto inicial do estilingue.
	var min_x = max(limit_left_pos + half_screen_width, camera_starting_x)
	var max_x = limit_right_pos - half_screen_width
	
	var min_y = limit_top_pos + half_screen_height
	var max_y = limit_bottom_pos - half_screen_height

	# Aplica os limites na câmera
	global_position.x = clamp(global_position.x, min_x, max_x)
	global_position.y = clamp(global_position.y, min_y, max_y)

func _unhandled_input(event):
	if current_state != State.FOLLOW:
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				drag_start = get_viewport().get_mouse_position()
				is_dragging = true
				current_state = State.MANUAL
			else:
				is_dragging = false
				# Se o jogador soltar a tela perto do estilingue, ela volta deslizando
				if global_position.distance_to(sling_position) < 250:
					current_state = State.SLINGSHOT

		if event is InputEventMouseMotion and is_dragging:
			var drag_end = get_viewport().get_mouse_position()
			var displacement = (drag_end - drag_start) * (1.0 / zoom.x)
			
			# MODIFICAÇÃO: Alteramos APENAS o eixo X durante o arrastar manual.
			# O Y permanece completamente imóvel.
			global_position.x -= displacement.x
			
			drag_start = drag_end

func set_target(new_target: Node2D):
	target = new_target
	current_state = State.FOLLOW

func reset_to_slingshot():
	target = null
	await get_tree().create_timer(1.5).timeout
	current_state = State.SLINGSHOT
