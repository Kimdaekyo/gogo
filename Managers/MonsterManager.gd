# res://Managers/MonsterManager.gd 참고 : globals autoload 자동 로드
extends Node

var monsters: Dictionary = {}

func _ready():
	load_monsters("res://Data/Monsters/")

func load_monsters(folder_path: String):
	var dir := DirAccess.open(folder_path)
	if dir:
		dir.list_dir_begin()
		var file_name = dir.get_next()
		while file_name != "":
			if file_name.ends_with(".tres"):
				var path = folder_path + file_name
				var monster_data = load(path)
				if monster_data is MonsterData:
					monsters[monster_data.id] = monster_data
			file_name = dir.get_next()
		dir.list_dir_end()

func get_monster(id: String) -> MonsterData:
	var original = monsters.get(id, null)
	if original:
		return original.duplicate(true)  # ✅ HP 등 개별화됨
	return null
