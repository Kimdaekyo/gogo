extends Node
class_name EventManager

var events: Dictionary = {}

func _ready():
	load_events("res://Data/Events/")

func load_events(path: String):
	var dir = DirAccess.open(path)
	if dir:
		dir.list_dir_begin()
		var file = dir.get_next()
		while file != "":
			if file.ends_with(".tres"):
				var ev = load(path + "/" + file)
				if ev is EventData:
					events[ev.id] = ev
					print("📜 이벤트 로드됨:", ev.id)
			file = dir.get_next()
		dir.list_dir_end()

func get_event(id: String) -> EventData:
	return events.get(id, null)
