extends Node

signal inventory_toggled

func _process(delta):
	if Input.is_action_just_pressed("inventory"):
		inventory_toggled.emit()
