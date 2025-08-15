# monster_slot.gd
extends Control

class_name monster_slot

var monster_data: MonsterData

func set_data(data: MonsterData):
	print("✅ monster_slot.set_data 호출됨! 이름:", data.name, " | HP:", data.hp)
	monster_data = data
	set("monster_data", data)
	set_meta("monster_data_check", true) #턴시스템 몬스터 살아있는지 확인
	$LayoutRoot/NameLabel.text = data.name
	set_icon(data.icon_path, data.iconsize)

	# 체력 설정 (max_hp 추가 반영)
	$LayoutRoot/HPBar.max_value = data.max_hp
	$LayoutRoot/HPBar.value = data.hp

	# HP 수치 라벨 표시
	if $LayoutRoot.has_node("HPLabel"):
		$LayoutRoot/HPLabel.text = "%d / %d" % [int(data.hp), int(data.max_hp)]

func update_health_bar():
	if $LayoutRoot.has_node("HPBar"):
		$LayoutRoot/HPBar.value = monster_data.hp

	if $LayoutRoot.has_node("HPLabel"):
		$LayoutRoot/HPLabel.text = "%d / %d" % [int(monster_data.hp), int(monster_data.max_hp)]



func set_icon(path: String, iconsize: int):
	var tex = load(path)
	if tex is Texture2D:
		$LayoutRoot/MonsterIcon.texture = tex

		var size = clamp(100 + iconsize * 5, 80, 300)
		$LayoutRoot/MonsterIcon.custom_minimum_size = Vector2(size, size)

	else:
		print("⚠ 아이콘 로드 실패:", path)

func die():
	print("💀 몬스터 죽음")
	set_meta("monster_data_check", false)

	var icon_path = monster_data.die_icon_path
	var tex = load(icon_path)

	if tex is Texture2D:
		var death_icon_node := $LayoutRoot/MonsterDieIcon
		death_icon_node.texture = tex
		death_icon_node.visible = true

		# ⚠ 반드시 전체 투명도 포함해서 보이도록 설정
		death_icon_node.modulate = Color(1, 1, 1, 1)

		# 사이즈 반영
		var size = clamp(100 + monster_data.iconsize * 5, 80, 300)
		death_icon_node.custom_minimum_size = Vector2(size, size)

		# 기존 요소 숨기기
		$LayoutRoot/MonsterIcon.visible = false
		$LayoutRoot/HPBar.visible = false
		$LayoutRoot/HPLabel.visible = false
		$LayoutRoot/NameLabel.visible = false

	else:
		print("⚠ 사망 아이콘 로드 실패:", icon_path)


func act():
	await _play_attack_motion()

	var card_ids = monster_data.cards
	if card_ids.is_empty():
		print("❌ 몬스터 카드 없음")
		return

	var companions = battle_TurnManager.get_companions_in_battle()
	if companions.is_empty():
		print("❌ 대상 없음")
		return

	while monster_data.sp_turn_remaining > 0:
		# 사용 가능한 카드만 필터링
		var usable_cards := []
		for card_id in card_ids:
			var card_data = CardManager.get_card(card_id)
			if card_data and card_data.sp_cost <= monster_data.sp_turn_remaining:
				usable_cards.append(card_data)

		if usable_cards.is_empty():
			print("❌ SP 부족으로 더 이상 사용할 수 있는 카드 없음")
			break

		var chosen_card = usable_cards.pick_random()
		monster_data.sp_turn_remaining -= chosen_card.sp_cost

		var target = companions.pick_random()
		chosen_card.effect_resource.apply(chosen_card, target, self)

		print("👹 몬스터 '%s' 이(가) '%s' 카드를 사용했다! (SP 소모: %d, 남은 SP: %d)" %
			[monster_data.name, chosen_card.name, chosen_card.sp_cost, monster_data.sp_turn_remaining])

		await get_tree().create_timer(0.3).timeout  # 행동 간 약간의 텀


func _play_attack_motion() -> void:
	var tween = create_tween()
	var original_pos = position
	var attack_offset = Vector2(-30, 0)  # 왼쪽으로 이동

	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(self, "position", original_pos + attack_offset, 0.1)
	tween.tween_property(self, "position", original_pos, 0.1)
	await tween.finished
