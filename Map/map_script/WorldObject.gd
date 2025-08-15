#WorldObject.gd
extends Area2D
class_name WorldObject

@export var data: WorldObjectData
@onready var anchor := $Anchor
var visual_instance: Node = null


func set_object_data(d: WorldObjectData):
	data = d
	call_deferred("_initialize_visual") # onready 보장 후 실행


func _initialize_visual():
	if visual_instance:
		visual_instance.queue_free()

	if not data:
		push_warning("❌ data 없음")
		return

	if data.visual_scene:
		visual_instance = data.visual_scene.instantiate()
		anchor.add_child(visual_instance)
		var sprite = visual_instance.get_node_or_null("AnimatedSprite2D")
		if sprite:
			sprite.play("idle")
	else:
		push_warning("❌ visual_scene 없음")

func _on_body_entered(body):
	if body.is_in_group("player"):
		show_message()
		set_process(false)  # 다시 안 뜨게 하려면 이거로 중복 방지

func show_message():
	var msg_label = preload("res://Map/scene/WorldObjectMessageLabel.tscn").instantiate()
	get_tree().current_scene.add_child(msg_label)
	msg_label.set_object_data(data)
