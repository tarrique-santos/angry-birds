extends GridContainer

@export var total_fases := 3

var botoes := []

func _ready():
	columns = 5

	for i in range(total_fases):
		var botao = Button.new()
		botao.custom_minimum_size = Vector2(120, 120)

		# 🎯 1. Monta o ID da fase exatamente como salvamos no ScoreManager (ex: "level_1")
		var fase_id = "level_" + str(i + 1)
		
		# 🏆 2. Puxa o recorde real do Autoload global usando o .get()
		# Se a fase ainda não tiver recorde salvo, ele assume 0 automaticamente por segurança
		var recorde_real = ScoreManager.recordes.get(fase_id, 0)

		# 📝 3. Aplica o recorde real no texto do botão
		botao.text = "Fase %d\nRecorde: %d" % [i + 1, recorde_real]

		botao.add_theme_font_size_override("font_size", 24)

		# Conecta o clique passando o número da fase
		botao.pressed.connect(_on_fase_pressionada.bind(i + 1))

		add_child(botao)
		botoes.append(botao)
		
func _on_fase_pressionada(fase: int):
	print("Fase clicada:", fase)
	# ⚠️ Lembrete: Garanta que suas cenas na pasta se chamem "Level1.tscn", "Level2.tscn", etc.
	get_tree().change_scene_to_file("res://scenes/Level" + str(fase) + ".tscn")


func _on_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/screens/Home.tscn")
