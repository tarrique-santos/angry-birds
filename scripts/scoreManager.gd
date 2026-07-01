extends Node

# 1. O SINAL QUE FALTAVA: Ele vai carregar o valor do score atualizado para quem quiser ouvir
signal score_updated(new_score: int)

var score := 0
var popup_scene: PackedScene = preload("res://scenes/ScorePopUp.tscn")

# 🏆 DICIONÁRIO DE RECORDES: Usa o level_id da cena como chave!
var recordes = {
	"level_1": 0,
	"level_2": 0,
	"level_3": 0
}

func add_score(points: int, pos: Vector2):
	score += points
	print("Pontuação total no terminal:", score)
	
	score_updated.emit(score)

	if popup_scene:
		var popup = popup_scene.instantiate()
		get_tree().current_scene.add_child(popup)
		popup.global_position = pos
		popup.z_index = 100 

		if popup.has_method("show_score"):
			popup.show_score(points)

# 💾 FUNÇÃO NOVA: Checa, atualiza e retorna o recorde da fase atual
func atualizar_e_pegar_recorde(fase_id: String, pontuacao_final: int) -> int:
	# Se a fase não existir no dicionário por segurança, a gente cria ela com 0
	if not recordes.has(fase_id):
		recordes[fase_id] = 0
		
	# Se a pontuação de agora for maior que o recorde antigo, atualiza!
	if pontuacao_final > recordes[fase_id]:
		recordes[fase_id] = pontuacao_final
		print("🎉 NOVO RECORDE PARA A FASE ", fase_id, ": ", pontuacao_final)
		
	return recordes[fase_id]

# 🧼 Lembra de zerar o score atual ao reiniciar o jogo
func zerar_score():
	score = 0
	score_updated.emit(score)
