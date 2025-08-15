#card_slot.gd
extends Control

var card_data: CardData
var original_position := Vector2()

func set_data(data: CardData):
	card_data = data
	$Card_front.texture = load("res://Template/Card/Card_front.png")
	$Card_front.custom_minimum_size = Vector2(200, 300)
	$CardName.text = data.name
	$Card_icon.texture = load(data.icon_path)
	$CostLabel.text = str(data.sp_cost)

	mouse_filter = MOUSE_FILTER_STOP

signal tooltip_requested(card_slot, card_data)
signal tooltip_hidden()

func _ready():
	original_position = position
	connect("mouse_entered", _on_mouse_entered)
	connect("mouse_exited", _on_mouse_exited)

func _on_mouse_entered():
	original_position = position
	z_index = 1
	emit_signal("tooltip_requested", self, card_data)
	var tween = create_tween()
	tween.tween_property(self, "position", original_position + Vector2(0, -30), 0.1)

func _on_mouse_exited():
	z_index = 0 
	emit_signal("tooltip_hidden")
	var tween = create_tween()
	tween.tween_property(self, "position", original_position, 0.1)



signal card_clicked(card)

func _gui_input(event):
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		emit_signal("card_clicked", self)
