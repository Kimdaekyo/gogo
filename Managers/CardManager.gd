# res://Managers/CardManager.gd 참고 : globals autoload 자동 로드
extends Node

var cards: Dictionary = {}

func _ready():
	load_cards("res://Data/Cards/")

func load_cards(folder_path: String):
	var dir := DirAccess.open(folder_path)
	if dir:
		dir.list_dir_begin()
		var file_name = dir.get_next()
		while file_name != "":
			if file_name.ends_with(".tres"):
				var card_path = folder_path + file_name
				var card = load(card_path)
				if card is CardData:
					cards[card.id] = card
			file_name = dir.get_next()
		dir.list_dir_end()

func get_card(id: String) -> CardData:
	return cards.get(id, null)
