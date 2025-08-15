# res://Data/Effect/BaseEffect.gd
extends Resource
class_name BaseEffect

# 하위 클래스에서 override하여 구체적인 효과 처리. 각 클래스마다 고유의 apply()가 있음.
func apply(card_data, target, user):
	pass

# 이펙트 씬을 표시하는 함수
func play_effect(card_data: CardData, target: Control) -> void:
	print("🎬 이펙트 경로:", card_data.effect_scene_path)
	var scene = load(card_data.effect_scene_path)
	print("📦 씬 로드 결과:", scene)

	if scene is PackedScene:
		var effect_node = scene.instantiate()
		var anchor = target.get_node_or_null("EffectAnchor") # "EffectAnchor"라는 노드 위치에 이펙트 표시.

		if anchor:
			effect_node.global_position = anchor.get_global_position()
			target.get_tree().root.add_child(effect_node)
			print("🎯 이펙트 위치:", effect_node.global_position)
		else:
			print("❌ EffectAnchor 못 찾음")

# 떠오르는 텍스트 표시용
func show_floating_text(target: Control, text: String, color: Color):
	if not is_instance_valid(target):
		return

	var label = preload("res://scene/floating_damage_label.tscn").instantiate()
	label.text = text
	label.modulate = color
	label.position = target.get_global_position()

	var scene_root = target.get_tree().root
	scene_root.add_child(label)

	var tween = label.create_tween()
	tween.tween_property(label, "position", label.position - Vector2(0, 40), 0.6)
	tween.tween_property(label, "modulate:a", 0.0, 0.6)
	tween.tween_callback(label.queue_free)

# 카드 중복 사용 체크
func can_use_card(card_data: CardData, user_id: String) -> bool:
	if not card_data.once_per_turn:
		return true

	if not battle_TurnManager.used_once_cards.has(user_id):
		return true

	return not card_data.id in battle_TurnManager.used_once_cards[user_id]

# 사용한 카드를 등록
func mark_card_used(card_data: CardData, user_id: String):
	if not card_data.once_per_turn:
		return

	if not battle_TurnManager.used_once_cards.has(user_id):
		battle_TurnManager.used_once_cards[user_id] = []

	battle_TurnManager.used_once_cards[user_id].append(card_data.id)
