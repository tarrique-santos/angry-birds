extends Bird

func use_ability():

	if ability_used:
		return

	ability_used = true

	# Red não possui habilidade especial
