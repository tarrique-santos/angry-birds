extends HBoxContainer # <-- Garanta que está escrito exatamente assim

@onready var texture_rect = $TextureRect
@onready var label = $Label

func set_bird_data(texture: Texture2D, count: int):
	texture_rect.texture = texture
	label.text = "x" + str(count + 1)
