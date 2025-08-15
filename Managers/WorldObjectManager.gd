extends Node
class_name WorldObjectManager

var objects: Dictionary = {}  # id → WorldObjectData

func _ready():
	load_objects("res://Data/WorldObjects/")  # 폴더 경로는 네 구조에 맞게

func load_objects(folder_path: String):
	var dir = DirAccess.open(folder_path)
	if not dir:
		push_error("❌ 오브젝트 데이터 폴더 열기 실패: " + folder_path)
		return

	dir.list_dir_begin()
	var file_name = dir.get_next()
	while file_name != "":
		if file_name.ends_with(".tres"):
			var path = folder_path + "/" + file_name
			var obj = load(path)
			if obj is WorldObjectData:
				if obj.id != "":
					objects[obj.id] = obj
					print("📦 오브젝트 로드됨:", obj.id)
				else:
					push_warning("⚠️ id가 비어있는 WorldObjectData:", path)
		file_name = dir.get_next()
	dir.list_dir_end()

func get_object(id: String) -> WorldObjectData:
	return objects.get(id, null)
