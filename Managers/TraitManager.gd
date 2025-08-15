# res://Managers/TraitManager.gd 참고 : globals autoload 자동 로드
extends Node

var traits: Dictionary = {}

func _ready():
	load_traits("res://Data/Traits/")

func load_traits(folder_path: String):
	var dir := DirAccess.open(folder_path)
	if dir:
		dir.list_dir_begin()
		var file_name = dir.get_next()
		while file_name != "":
			if file_name.ends_with(".tres"):
				var path = folder_path + file_name
				var trait_data = load(path)
				if trait_data is TraitData:
					traits[trait_data.id] = trait_data
			file_name = dir.get_next()
		dir.list_dir_end()



func get_trait(id: String) -> TraitData:
	return traits.get(id, null)
