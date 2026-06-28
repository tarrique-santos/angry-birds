extends Label

func _ready():
	# 1. Nos conectamos ao sinal do Autoload assim que o jogo começa
	# (Se o nome do seu Autoload no Project Settings for diferente de 'scoreManager', mude aqui)
	ScoreManager.score_updated.connect(_on_score_updated)
	
	# 2. Mostra o valor inicial (provavelmente 0)
	text = "Score: " + str(ScoreManager.score)

# 3. Essa função roda SOZINHA toda vez que o scoreManager emitir o sinal!
func _on_score_updated(new_score: int):
	text = "Score: " + str(new_score)
