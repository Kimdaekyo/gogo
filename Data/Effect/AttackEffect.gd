# res://Data/Effect/AttackEffect.gd
extends BaseEffect
class_name AttackEffect

# 힘: 최소데미지, 최대데미지의 기본데미지 1씩 증가
# 방어력 : 방어력 1당 1% 피해감소.


func apply(card_data, target, user) -> bool:
	print("🔥 공격 효과 실행 중:", card_data.name)
	var all_miss := true

	# 🎯 대상 정보 플레이어 캐릭터인지 몬스터인지에 따라 데이터를 다르게 가져옴.
	var target_data = null
	if target is CompanionPortrait:
		var id = target.companion_id
		target_data = battle_TurnManager.active_companions.get(id)
	elif target is monster_slot:
		target_data = target.monster_data
	else:
		push_error("❌ 지원되지 않는 타겟 타입: " + str(target))
		return true

	# 🙋 사용자 정보
	var user_data = null
	if user is CompanionPortrait:
		var id = user.companion_id
		user_data = battle_TurnManager.active_companions.get(id)
	elif user is monster_slot:
		user_data = user.monster_data
	elif user is CompanionData or user is MonsterData:
		user_data = user
	else:
		push_error("❌ 지원되지 않는 사용자(user) 타입: " + str(user))
		return true

	# 💥 타격 루프
	for i in range(card_data.hit_count):
		# 명중판정
		var final_hit_chance = card_data.hit_chance * (1.0 - target_data.evasion_rate)
		if randf() > final_hit_chance:
			show_floating_text(target, "MISS", Color.SKY_BLUE)
		else:
			all_miss = false
			var is_crit = randf() < card_data.critical_chance

			# 능력치 기반 데미지 계산 (힘 보정)
			var min_damage = card_data.attack_min + user_data.strength
			var max_damage = card_data.attack_max + user_data.strength
			var damage = randi_range(min_damage, max_damage)

			if is_crit:
				damage *= 2  # 크리티컬 배수

			# 방어력 비율 감산 적용 (1당 1%)
			var reduction = damage * (target_data.defense / 100.0)
			damage = max(round(damage - reduction), 0)

			target_data.hp -= damage

			# 데미지 수치 띄우기, 이펙트 씬 표시
			var color = Color.RED if is_crit else Color.WHITE
			show_floating_text(target, str(int(damage)), color)
			play_effect(card_data, target)

			# 사망 처리
			if target_data.hp <= 0:
				if target.has_method("die"):
					target.die()
				else:
					target.queue_free()
				# 경험치 획득
				if user_data is CompanionData and target_data is MonsterData:
					var exp_gain = target_data.Experience_plus
					user_data.Experience_value += exp_gain
					print("✨ 경험치 획득:", exp_gain, "현재 경험치:", user_data.Experience_value)
					Level_Manager.check_level_up(user_data)
					
				# ───── 드롭 처리 ─────
				if target_data is MonsterData:
					var drop_count = target_data.drop_items.size()
					for idx in range(drop_count):
						var drop_id = target_data.drop_items[idx]
						var drop_rate = target_data.drop_rates[idx] if idx < target_data.drop_rates.size() else 0.0
						if randf() < drop_rate:
							var item_res = ItemManager.get_item(drop_id)
							if item_res:
								var item_inst = item_res.duplicate()
								var err = Player.data.inventory.add_item(item_inst)
								if err == OK:
									print("🎁 아이템 드롭:", drop_id)
								else:
									push_warning("⚠️ 인벤토리에 공간이 없습니다: " + drop_id)
				break
			# HP 바 갱신 (아군인 경우)
			elif target is CompanionPortrait:
				target.update_bars()

		# ✅ 공격 간 텀 추가 동시에 데미지가 들어가지 않도록
		if i < card_data.hit_count - 1:
			await target.get_tree().create_timer(0.3).timeout

	return all_miss
