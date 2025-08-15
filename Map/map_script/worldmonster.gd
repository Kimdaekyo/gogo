extends Area2D
class_name WorldMonster

@export var monster_id: String = ""

@onready var anchor := $Anchor
@onready var icon_node := $Sprite2D

var visual_instance: Node = null
var monster_data: MonsterData

func set_monster_data(data: MonsterData):
	if not data:
		push_warning("❌ set_monster_data: 유효하지 않은 데이터")
		return

	print("📦 set_monster_data 호출됨:", data.id)
	monster_data = data

	# 아이콘 노드 표시
	var tex = load(monster_data.world_icon_path)
	if tex is Texture2D and icon_node:
		icon_node.texture = tex
		icon_node.modulate = Color(1, 1, 1, 1)
		icon_node.z_index = 10
	else:
		push_warning("⚠️ 텍스처 로드 실패 또는 아이콘 노드 없음")

	# 트리에 들어와 있다면 바로 시각화
	if is_inside_tree() and anchor:
		_initialize_visual()

func _ready():
	# 트리에 붙은 이후에 set_monster_data가 완료되었는지 확인
	if monster_data and not visual_instance and anchor:
		_initialize_visual()

func _initialize_visual():
	if not monster_data:
		push_warning("❌ monster_data 없음")
		return

	# 기존 anchor 하위 노드 제거
	for child in anchor.get_children():
		child.queue_free()

	if monster_data.world_visual_scene:
		visual_instance = monster_data.world_visual_scene.instantiate()
		anchor.add_child(visual_instance)

		var sprite = visual_instance.get_node_or_null("AnimatedSprite2D")
		if sprite:
			sprite.play("idle")
	else:
		var sprite = Sprite2D.new()
		var tex = load(monster_data.world_icon_path)
		if tex is Texture2D:
			sprite.texture = tex
			sprite.z_index = 10
			sprite.modulate = Color(1, 1, 1, 1)
			anchor.add_child(sprite)
		else:
			push_warning("⚠️ 아이콘 텍스처 없음")

func _on_body_entered(body):
	if not monster_data:
		push_warning("❌ 충돌 시 monster_data 없음")
		return

	if body.is_in_group("player"):
		print("⚔️ 전투 시작! 충돌 몬스터:", monster_data.id)
		get_tree().call_group("map_scene", "start_battle", monster_data.id)
		queue_free()

func start_battle_with_this_monster():
	if not monster_data:
		push_warning("❌ 수동 전투 호출 시 monster_data 없음")
		return

	print("⚔ 전투 시작 요청:", monster_data.id)
	get_tree().call_group("map_scene", "start_battle", monster_data.id)
