extends Node

const SAVE_PATH = "user://save_game.cfg"
var config = ConfigFile.new()

# Estrutura padrão de progresso do jogador
var progresso = {
	"level_1": { "desbloqueado": true, "high_score": 0 },
	"level_2": { "desbloqueado": false, "high_score": 0 },
	"level_3": { "desbloqueado": false, "high_score": 0 }
}

func _ready():
	carregar_jogo()

# Salva o score e desbloqueia a próxima fase
func salvar_vitoria(fase_atual: String, score_final: int, proxima_fase: String = ""):
	# Atualiza o High Score se a pontuação atual for maior
	if score_final > progresso[fase_atual]["high_score"]:
		progresso[fase_atual]["high_score"] = score_final
		
	# Desbloqueia a próxima fase (se houver uma)
	if proxima_fase != "" and progresso.has(proxima_fase):
		progresso[proxima_fase]["desbloqueado"] = true
		
	# Grava os dados fisicamente no computador/celular do jogador
	for fase in progresso.keys():
		config.set_value("Progresso", fase, progresso[fase])
	config.save(SAVE_PATH)
	print("Jogo Salvo com sucesso!")

# Carrega os dados quando o jogo abre
func carregar_jogo():
	if config.load(SAVE_PATH) == OK:
		for fase in progresso.keys():
			if config.has_section_key("Progresso", fase):
				progresso[fase] = config.get_value("Progresso", fase)
