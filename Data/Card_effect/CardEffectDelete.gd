# CardEffectDelete.gd
extends Node2D

@export var animation_node_path: NodePath = "AnimatedSprite2D"

func _ready():
	var sprite = get_node(animation_node_path)
	if sprite and sprite.has_signal("animation_finished"):
		sprite.play("default")
		sprite.animation_finished.connect(func(): queue_free())

		# ✅ 효과음 재생
		var sfx = $AudioStreamPlayer
		if sfx: sfx.play()
	else:
		await get_tree().create_timer(0.5).timeout
		queue_free()
