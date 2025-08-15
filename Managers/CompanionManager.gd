# res://Managers/CompanionManager.gd 참고 : globals autoload 자동 로드
extends Node

var companions: Dictionary = {}

func _ready():
	load_companions("res://Data/Companions/")

func load_companions(folder_path: String):
	var dir := DirAccess.open(folder_path)
	if dir:
		dir.list_dir_begin()
		var file_name = dir.get_next()
		while file_name != "":
			if file_name.ends_with(".tres"):
				var path = folder_path + file_name
				var comp = load(path)
				if comp is CompanionData:
					companions[comp.id] = comp
			file_name = dir.get_next()
		dir.list_dir_end()

func get_companion(id: String) -> CompanionData:
	var original = companions.get(id, null)
	if original:
		return original.duplicate(true)  # ✅ 깊은 복사로 리소스 공유 방지
	return null
