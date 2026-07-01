extends Control

var next_level_id: String = ""

# 🎯 Usando o Nome Único (%) para o botão não quebrar se mudar de lugar na árvore
@onready var rest = %restart 

func _ready():
	# 1. Garante que o painel comece totalmente escondido ao iniciar o jogo
	visible = false 
	
	# 2. Conecta o clique do botão de reiniciar de forma segura
	if rest:
		rest.pressed.connect(_on_btn_reiniciar_pressed)
	else:
		print("⚠️ AVISO: O botão %restart não foi encontrado como Nome Único na cena.")


# 📦 Função que recebe o pacote de dados do level.gd
func mostrar_resultado(data: Dictionary):
	visible = true
	
	if has_node("Panel"):
		$Panel.visible = true

	# 🛡️ Busca os nós de forma segura para evitar o erro de 'null instance'
	var lbl_score = get_node_or_null("Panel/score")
	var lbl_record = get_node_or_null("Panel/record")
	var lbl_status = get_node_or_null("Panel/Status")
	#var btn_proxima = get_node_or_null("Panel/BtnProxima")

	# 📝 Atualiza a pontuação atual
	if lbl_score:
		lbl_score.text = "Score: %d" % data["score"]

	# 📝 Atualiza o recorde
	if lbl_record:
		lbl_record.text = "Record: %d" % data["record"]

	# 🏆 Altera o texto principal APENAS entre Vitória ou Derrota
	if lbl_status:
		if data["vitoria"]:
			lbl_status.text = "VITÓRIA"
		else:
			lbl_status.text = "DERROTA"

	# Armazena o ID da próxima fase enviado
	if data.has("next_level_id"):
		next_level_id = data["next_level_id"]

	# ⏭️ Controle do botão de avançar (só aparece na vitória e se não for a última fase)
	var proxima_existe = data["fase"] < 3
	#if btn_proxima:
		#btn_proxima.visible = data["vitoria"] and proxima_existe


# 🔄 Função conectada via código para reiniciar a fase do zero
func _on_btn_reiniciar_pressed():
	print("Botão de reiniciar clicado! Recarregando a fase atual...")
	get_tree().reload_current_scene()


func _on_voltar_pressed() -> void:
	print("select")
	get_tree().change_scene_to_file("res://scenes/screens/LevelSelect.tscn")
