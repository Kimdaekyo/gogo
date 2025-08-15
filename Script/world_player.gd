extends CharacterBody2D
class_name WorldPlayer

@onready var camera := $Camera2D

func _ready():
	camera.enabled = true
	camera.make_current()

const SCREEN_BORDER = 20
const CAMERA_SPEED = 600

func _process(delta):
	var viewport := get_viewport()
	var mouse_pos = viewport.get_mouse_position()
	var screen_size = viewport.get_visible_rect().size
	var move = Vector2.ZERO

	if mouse_pos.x < SCREEN_BORDER:
		move.x = -1
	elif mouse_pos.x > screen_size.x - SCREEN_BORDER:
		move.x = 1

	if mouse_pos.y < SCREEN_BORDER:
		move.y = -1
	elif mouse_pos.y > screen_size.y - SCREEN_BORDER:
		move.y = 1

	if move != Vector2.ZERO:
		$Camera2D.global_position += move.normalized() * CAMERA_SPEED * delta
