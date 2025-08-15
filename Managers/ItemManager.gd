# res://Managers/ItemManager.gd 참고 : globals autoload 자동 로드
extends Node

var items: Dictionary = {}

func _ready():
	load_items("res://Data/Items/")

func load_items(folder_path: String):
	var dir := DirAccess.open(folder_path)
	if dir:
		dir.list_dir_begin()
		var file_name = dir.get_next()
		while file_name != "":
			if file_name.ends_with(".tres"):
				var item_path = folder_path + file_name
				var item = load(item_path)
				if item is InventoryItem:
					items[item.id] = item
			file_name = dir.get_next()
		dir.list_dir_end()

func get_item(id: String) -> InventoryItem:
	return items.get(id, null)
