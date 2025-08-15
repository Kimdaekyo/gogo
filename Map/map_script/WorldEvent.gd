# res://Map/map_script/WorldEvent.gd
extends Area2D
class_name WorldEvent

@export var data: EventData
@onready var anchor := $Anchor
@onready var icon_node := $Sprite2D
var visual_instance: Node = null

func set_event_data(d: EventData):
	data = d
	call_deferred("_initialize_visual") # onready 보장 후 실행

func _initialize_visual():
	if visual_instance:
		visual_instance.queue_free()
		
	if not data:
		push_warning("❌ EventData 없음")
		return

	if data.visual_scene:
		visual_instance = data.visual_scene.instantiate()
		anchor.add_child(visual_instance)
	else:
		var tex = load(data.icon_path)
		if tex is Texture2D:
			icon_node.texture = tex
			icon_node.visible = true
		else:
			push_warning("⚠️ 아이콘 로드 실패 또는 없음")
