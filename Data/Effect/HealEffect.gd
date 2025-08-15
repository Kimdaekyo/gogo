# res://Data/Effect/HealEffect.gd
extends BaseEffect
class_name HealEffect

func apply(card_data, target, user):
	# 🛡️ 카드 사용 후 동료 클릭 시 카드 선택 UI가 안 뜨게 플래그 설정
	if target is Node:
		var battle_scene = target.get_tree().current_scene
		if battle_scene:
			battle_scene.ignore_next_companion_select = true



	var data = null

	if target is CompanionPortrait:
		var id = target.companion_id
		data = battle_TurnManager.active_companions.get(id)
	elif target is monster_slot:
		data = target.monster_data
	else:
		push_error("❌ 지원되지 않는 힐 대상: " + str(target))
		return

	# 회복 적용
	data.hp = clamp(data.hp + card_data.heal, 0, data.max_hp)
	play_effect(card_data, target)
	
	if target is CompanionPortrait:
		target.update_bars()
	elif target is monster_slot:
		target.update_health_bar()

	show_floating_text(target, "+" + str(card_data.heal), Color.GREEN)  # 힐용
