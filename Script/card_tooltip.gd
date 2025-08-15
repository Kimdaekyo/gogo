#card_tooltip.gd

extends Control

var card_data: CardData

func set_data(data: CardData):
	card_data = data
	
	# 뒷면 템플릿
	$Card_back.texture = load("res://Template/Card/Card_back.png")
	$Card_back.custom_minimum_size = Vector2(200, 300)

	# 설명과 타입
	$Description.text = data.description
	$Card_type.text = data.card_type
