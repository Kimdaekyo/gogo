#battle_scene.gd
extends Control



var card_tooltip: Control = null  #카드에 마우스를 올렸을 때 뜨는 툴팁 UI
var selected_card: Control = null  #현재 플레이어가 선택한 카드 슬롯
var selected_card_owner_id: String = ""  #선택된 카드의 소유자 ID (즉, 어떤 동료가 이 카드를 사용하는지)

#전투 씬에 표시되는 배경 이미지 노드
@onready var background_image := $BackgroundImage

#전투 씬에서 사용할 배경 이미지를 무작위로 설정하는 함수
func set_battle_background(background_paths: Array[String]):
	if background_paths.is_empty():
		return

	var picked_path = background_paths.pick_random()
	var tex = load(picked_path)

	if tex is Texture2D:
		$BackgroundImage.texture = tex
		print("🖼️ 전투 배경 적용:", picked_path)
	else:
		print("❌ 전투 배경 텍스처 로드 실패:", picked_path)


func _ready():
	set_process_unhandled_input(true)  #_unhandled_input(event) 함수를 받을 수 있도록 설정.
	add_to_group("battle_ui")  #이 씬을 "battle_ui"라는 이름의 그룹에 추가.


	# battle_TurnManager는 AutoLoad된 전투 턴 시스템 시그널 연결
	battle_TurnManager.player_turn_started.connect(_on_player_turn_started)  #플레이어 턴 시작: 버튼 활성화
	battle_TurnManager.enemy_turn_started.connect(_on_enemy_turn_started)  #적 턴 시작: 버튼 비활성화
	battle_TurnManager.battle_won.connect(_on_battle_won)  #전투 승리: 승리 연출 + 맵 복귀
	battle_TurnManager.battle_lost.connect(_on_battle_lost)  #전투 패배: 패배 연출 + 씬 리셋

	# 전투시작시 동료 데이터 출력 (디버그용)
	print("🧠 등록된 동료 목록: ", Player.get_companions())
	print("🔍 전투용 복사본 등록 시작")
	for id in Player.data.companions:
		var comp = battle_TurnManager.active_companions.get(id)
		if comp:
			print("🆔", id, " 인스턴스 ID:", str(comp.get_instance_id()))
		else:
			print("❌", id, " 등록 실패")


# 전투 UI에서 몬스터들을 화면에 표시하는 함수
func display_monsters(monster_ids: Array[String]):
	var monster_container = $MonsterDisplay  #컨테이너에 몬스터 이미지노드 연결
	monster_container.get_children().map(func(c): c.queue_free())  #기존에 몬스터슬롯을 삭제해 초기화

	var count = monster_ids.size()  #몬스터 수
	var spacing = 280  #몬스터 간 간격
	var center_x = monster_container.size.x / 2  #컨테이너 중앙 x좌표
	var base_y = 50  #몬스터의 기본 Y 위치 (살짝 위아래로 퍼지게 하기 위해)

	for i in monster_ids.size():
		var id = monster_ids[i]  #ID를 이용해 해당 몬스터 데이터를 가져옴.
		var monster_data = MonsterManager.get_monster(id)
		if monster_data:
			# monster_slot.tscn 씬을 인스턴스하고 몬스터 데이터를 주입.
			var monster = preload("res://scene/monster_slot.tscn").instantiate()
			monster.set_data(monster_data)
			# 이 슬롯이 마우스 이벤트를 받도록 함.
			monster.mouse_filter = Control.MOUSE_FILTER_STOP
			# 이 몬스터 슬롯을 클릭했을 때, _on_monster_clicked()로 이벤트 전달
			monster.gui_input.connect(func(event): _on_monster_clicked(event, monster))

			# 가운데 정렬하기 위한 오프셋 계산
			# offset_x: 좌우로 퍼트리는 기준
			# offset_y: 가운데 몬스터일수록 위에, 양 끝은 아래로 내려감 (삼각형 형태 배치)
			var offset_x = (i - (count - 1) / 2.0) * spacing
			var offset_y = abs(i - (count - 1) / 2.0) * 50
			# 몬스터를 위치시킨 뒤 컨테이너에 추가
			monster.position = Vector2(center_x + offset_x, base_y + offset_y)
			monster_container.add_child(monster)

# 전투 UI에서 동료들을 화면에 표시하는 함수
func display_companions():
	var slots = [
		$CompanionPanel/CompanionSlot1,
		$CompanionPanel/CompanionSlot2,
		$CompanionPanel/CompanionSlot3,
		$CompanionPanel/CompanionSlot4
	]
	# 동료 ID 가져오기
	var companion_ids = Player.get_companions()
	print("🧠 등록된 동론 목록:", companion_ids)

	for i in range(companion_ids.size()):
		var id = companion_ids[i]
		var base_data = CompanionManager.get_companion(id)
		if not base_data:
			print("❌ base_data 가져오기 실패:", id)
			continue

		if i < slots.size():
			# 📦 deep copy 생성
			var instance = base_data.duplicate(true)

			# 💉 PlayerState에 저장된 hp/sp 주입
			if Player.data.companion_status.has(id):
				var stat = Player.data.companion_status[id]
				print("💾 저장된 상태(" + id + "):", stat)
				instance.hp = stat.get("hp", instance.hp)
				instance.sp = stat.get("sp", instance.sp)
				instance.level = stat.get('level', instance.level)
				instance.strength = stat.get('strength', instance.strength)
				instance.agility = stat.get('agility', instance.agility)
				instance.wisdom = stat.get('wisdom', instance.wisdom)
				instance.luck = stat.get('luck', instance.luck)
				instance.defense = stat.get('defense', instance.defense)
				instance.sp_consumption = stat.get('sp_consumption', instance.sp_consumption)
				instance.evasion_rate = stat.get('evasion_rate', instance.evasion_rate)
				instance.speed = stat.get('speed', instance.speed)
				instance.crit_rate = stat.get('crit_rate', instance.crit_rate)
				instance.Experience_value = stat.get('Experience_value', instance.Experience_value)
				print("💉 적용된 능력치 -", id,": HP =", instance.hp,", SP =", instance.sp,", STR =", 
				instance.strength,", AGI =", instance.agility,", WIS =", instance.wisdom,", LUCK =", 
				instance.luck,", Experience_value =", instance.Experience_value)
			else:
				print("⚠️ 저장된 상태 없음 - 기본값 사용:", id)

			# TurnManager에 등록
			battle_TurnManager.active_companions[id] = instance
			print("🆔" + id + " 인스턴스 ID:" + str(instance.get_instance_id()))

			# 👤 포트레잇 생성 및 연결
			var portrait = preload("res://scene/companion_portrait.tscn").instantiate()
			portrait.set_data(id)
			slots[i].add_child(portrait)
			portrait.gui_input.connect(func(event): _on_companion_clicked(event, portrait))

	print("✅ active_companions 상태:", battle_TurnManager.active_companions)


# 동료 클릭 -> 동료의 카드를 CardPanel에 표시 -> 카드에 클릭, 툴팁 이벤트 연결 함수
func on_companion_selected(companion_id: String):
	# 카드 패널의 기존 카드들을 초기화 새동료를 선택하면 기존카드 제거되는것
	var card_panel = $CardPanel
	card_panel.clear_cards()

	# 해당 동료가 가진 카드 ID리스트 가져옴
	var card_ids = Player.get_cards_for(companion_id)
	# 각 카드 ID에 해당하는 카드 리소스를 가져옴
	for card_id in card_ids:
		var card_data = CardManager.get_card(card_id)
		# 카드 시각 요소를 인스턴스
		if card_data:
			var card = card_panel.add_card(card_data)

			# 클릭 시 어떤 카드인지, 누구의 카드인지 함께 넘겨 _on_card_selected() 호출
			card.card_clicked.connect(func(c): _on_card_selected(c, companion_id))
			# 마우스 올리면 툴팁 표시, 나가면 툴팁 삭제
			card.tooltip_requested.connect(show_card_tooltip)
			card.tooltip_hidden.connect(hide_card_tooltip)
	await card_panel.update_layout_after_all_added()

# 카드에 마우스를 올렸을 때, 그 카드의 정보(툴팁)를 화면에 표시 함수
func show_card_tooltip(card_slot: Control, card_data: CardData):
	# 기존에 뜬 툴팁이 있다면 제거해서 중복 생성 방지
	if card_tooltip and is_instance_valid(card_tooltip):
		card_tooltip.queue_free()
	# CardTooltip.tscn을 인스턴스화
	var tooltip_scene = preload("res://scene/CardTooltip.tscn")
	var tooltip = tooltip_scene.instantiate()
	# 카드 정보를 주입
	tooltip.set_data(card_data)
	tooltip.name = "CardTooltip"
	get_tree().root.add_child(tooltip)
	card_tooltip = tooltip
	# 다음 프레임까지 대기: tooltip의 크기를 정확히 얻기 위함, 툴팁을 카드 위에 위치
	await get_tree().process_frame
	var global_pos = card_slot.get_global_position()
	tooltip.position = global_pos - Vector2(0, tooltip.size.y + 40)

# 마우스를 카드에서 뗐을 때, 툴팁을 제거하는 함수
func hide_card_tooltip():
	if card_tooltip and is_instance_valid(card_tooltip):
		card_tooltip.queue_free()
		card_tooltip = null

# 플레이어가 카드를 클릭했을 때 선택된 카드로 등록하고,마우스 커서를 타입에 맞게 변경.
func _on_card_selected(card: Control, owner_id: String):
	selected_card = card
	selected_card_owner_id = owner_id  # 누가 이 카드를 사용하는지 저장
	var cursor_path = "res://Template/cursor/attack_cursor.png"
	if card.card_data.card_type == "회복":
		cursor_path = "res://Template/cursor/magic_cursor.png"
	Input.set_custom_mouse_cursor(load(cursor_path))
	print("🃏 카드 선택됨:", card.card_data.name, "소유자:", owner_id)


# 우클릭 시 선택된 카드를 취소 함수
func _input(event: InputEvent):
	if selected_card and event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
			print("❎ 우클릭으로 카드 선택 취소")
			Input.set_custom_mouse_cursor(null)
			selected_card = null


# 몬스터 클릭 시 공격 카드 실행 로직 처리
func _on_monster_clicked(event: InputEvent, monster_node: Control):
	# 마우스 클릭 + 카드가 선택된 경우만 처리
	if event is InputEventMouseButton and event.pressed and selected_card:
		var card_data: CardData = selected_card.card_data

		# 회복카드로는 몬스터 공격 불가 → 경고 출력 후 리턴
		if card_data.card_type != "공격":
			print("⚠ 몬스터는 공격 카드로만 대상 지정 가능")
			return
		
		# 몬스터가 이미 죽었는지 확인
		if monster_node.has_meta("monster_data_check") and not monster_node.get_meta("monster_data_check", true):
			print("☠️ 이 몬스터는 이미 죽었습니다.")
			return

		var companion_id = selected_card_owner_id
		var companion_data = battle_TurnManager.active_companions[companion_id]

		# 카드 사용 조건 체크, 카드 중복 사용 금지
		if card_data.once_per_turn and battle_TurnManager.used_once_cards.has(companion_id):
			if card_data.id in battle_TurnManager.used_once_cards[companion_id]:
				print("⚠️ 이 카드는 이번 턴에 이미 사용되었습니다.")
				return

		# SP 부족 시 애니메이션 경고
		if companion_data.sp < card_data.sp_cost:
			print("❌ SP 부족! 카드 사용 불가")
			var tween = selected_card.create_tween()
			tween.tween_property(selected_card, "position:x", selected_card.position.x + 10, 0.05).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			tween.tween_property(selected_card, "position:x", selected_card.position.x - 10, 0.05)
			tween.tween_property(selected_card, "position:x", selected_card.position.x, 0.05)
			Input.set_custom_mouse_cursor(null)
			selected_card = null
			return
			
		# 🔒 턴당 사용 가능 SP 초과 여부 확인
		if companion_data.sp_turn_remaining < card_data.sp_cost:
			print("⚠️ 턴당 사용 가능 SP 부족! 현재 잔여: %d / 필요: %d" % [companion_data.sp_turn_remaining, card_data.sp_cost])
			var tween = selected_card.create_tween()
			tween.tween_property(selected_card, "position:x", selected_card.position.x + 10, 0.05).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			tween.tween_property(selected_card, "position:x", selected_card.position.x - 10, 0.05)
			tween.tween_property(selected_card, "position:x", selected_card.position.x, 0.05)
			Input.set_custom_mouse_cursor(null)
			selected_card = null
			return

		# 카드 사용 처리 SP 소모 및 UI 업데이트
		companion_data.sp -= card_data.sp_cost
		companion_data.sp_turn_remaining -= card_data.sp_cost
		print("🧠 턴당 SP 차감됨: %d → 남은: %d" % [card_data.sp_cost, companion_data.sp_turn_remaining])
		update_all_companion_bars()

		# 카드의 실제 효과를 비동기로 실행 (이펙트 리소스가 실행됨), 명중 여부도 리턴
		var was_miss = await card_data.effect_resource.apply(card_data, monster_node, companion_data)
		# 미스일 경우 회피 애니메이션, 명중이면 흔들림 애니메이션
		if was_miss:
			dodge_monster_on_miss(monster_node)
		else:
			shake_monster(monster_node)

		monster_node.update_health_bar()

		# 이번 턴에 사용한 카드로 기록 후 once_per_turn 등록
		if card_data.once_per_turn:
			if not battle_TurnManager.used_once_cards.has(companion_id):
				battle_TurnManager.used_once_cards[companion_id] = []
			battle_TurnManager.used_once_cards[companion_id].append(card_data.id)

		Input.set_custom_mouse_cursor(null)
		selected_card = null

# 전투 중 SP나 HP가 변할 때 모든 동료의 상태바를 업데이트
func update_all_companion_bars():
	for slot in $CompanionPanel.get_children():
		for portrait in slot.get_children():
			if portrait.has_method("update_bars"):
				portrait.update_bars()

var ignore_next_companion_select := false

# 동료 클릭 처리 함수, 카드 선택되어있을 경우-> 카드 실행, 카드 선택 안되어있으면 동료선택.
func _on_companion_clicked(event: InputEvent, portrait_node: Control):
	if event is InputEventMouseButton and event.pressed:
		# 카드 선택 상태 확인
		if selected_card:
			var card_data: CardData = selected_card.card_data

			# 이 클릭은 회복 카드 사용의 대상 지정으로 취급
			if card_data.card_type == "회복":
				var target_id = portrait_node.companion_id
				var user_id = selected_card_owner_id
				# 회복 사용시 사용자/대상 유효성 검사
				var user_data = battle_TurnManager.active_companions.get(user_id)
				var target_data = battle_TurnManager.active_companions.get(target_id)

				if not user_data or not target_data:
					print("❌ 유효하지 않은 사용자 또는 대상")
					return

				# 턴당 1회 제한 카드 검사
				if card_data.once_per_turn:
					if battle_TurnManager.used_once_cards.has(user_id) and card_data.id in battle_TurnManager.used_once_cards[user_id]:
						print("⚠️ 이 회복 카드는 이번 턴에 이미 사용되었습니다.")
						return

				# SP 부족 시 커서 초기화 후 취소
				if user_data.sp < card_data.sp_cost:
					print("❌ SP 부족! 카드 사용 불가")
					Input.set_custom_mouse_cursor(null)
					selected_card = null
					return
					
				if user_data.sp_turn_remaining < card_data.sp_cost:
					print("⚠️ 회복 카드 - 턴당 사용 가능 SP 부족! 남은: %d / 필요: %d" % [user_data.sp_turn_remaining, card_data.sp_cost])
					Input.set_custom_mouse_cursor(null)
					selected_card = null
					return


				# ✅ 회복 처리(SP 소모 후 effect_resource에 정의된 회복 로직 실행)
				user_data.sp -= card_data.sp_cost
				user_data.sp_turn_remaining -= card_data.sp_cost
				print("🧠 회복 후 남은 턴당 SP:", user_data.sp_turn_remaining)
				print("💧 회복 카드 사용됨:", card_data.name, "사용자:", user_id, "대상:", target_id)

				await card_data.effect_resource.apply(card_data, portrait_node, user_data)

				update_all_companion_bars() # 상태바 갱신
				Input.set_custom_mouse_cursor(null) # 마우스 커서 초기화
				selected_card = null # 카드 선택 취소

				# 턴당 1회 제한 카드 처리 기록
				if card_data.once_per_turn:
					if not battle_TurnManager.used_once_cards.has(user_id):
						battle_TurnManager.used_once_cards[user_id] = []
					battle_TurnManager.used_once_cards[user_id].append(card_data.id)

				# ✅ 회복 직후 동료 클릭 무시 플래그 설정
				ignore_next_companion_select = true
				return

		# ✅ 이전 클릭이 회복 직후라면 카드 선택 UI 무시
		if ignore_next_companion_select:
			ignore_next_companion_select = false
			return

		# 회복 카드가 아닐 때는 해당 동료의 카드를 UI에 표시하는 선택 동작만 수행
		on_companion_selected(portrait_node.companion_id)
		print("🖱️ 선택된 동료:", portrait_node.companion_id)

# 공격이 성공했을 때 몬스터를 흔들리게 하는 연출
func shake_monster(monster_node: Control):
	var tween = monster_node.create_tween()
	var original_pos = monster_node.position
	var strength = 10 #흔들림 강도

	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

# 좌우로 총 3번 흔들기 (총 6회 이동)
	for i in range(3):
		tween.tween_property(monster_node, "position:x", original_pos.x + strength, 0.02)
		tween.tween_property(monster_node, "position:x", original_pos.x - strength, 0.02)
# 마지막엔 원래 위치로 복귀
	tween.tween_property(monster_node, "position:x", original_pos.x, 0.02)

# 공격이 빗나갔을 때 회피 연출 (살짝 옆으로 피함)
func dodge_monster_on_miss(monster_node: Control):
	var tween = monster_node.create_tween()
	var original_pos = monster_node.position
	var dodge_distance = 50 # 좌우로 피하는 거리

	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
# 오른쪽으로 회피 → 천천히 원위치
	tween.tween_property(monster_node, "position", original_pos + Vector2(dodge_distance, 0), 0.1)
	tween.tween_property(monster_node, "position", original_pos, 0.2)

# 플레이어 턴이 시작될 때 UI 처리
func _on_player_turn_started():
	print("🎮 플레이어 턴 시작됨")
	$EndTurnButton.disabled = false # 턴 종료 버튼 활성화
	# 초기화 또는 카드 선택 유도 로직 필요시 여기에 추가

# 적의 턴이 시작될 때 UI 처리
func _on_enemy_turn_started():
	print("👹 적 턴 시작됨")
	$EndTurnButton.disabled = true # 플레이어가 턴 종료 버튼을 못 누르게 비활성화
	# UI 잠금, 자동 AI 행동 처리 등은 여기서 추가 가능

# 플레이어가 전투에서 승리했을 때 처리
func _on_battle_won():
	print("🎉 승리 연출 보여주기")
	# 1초 동안 승리 애니메이션/효과 연출할 수 있는 시간 줌
	await get_tree().create_timer(1.0).timeout
	save_companion_status()
	print("✅ 전투 종료 후 상태 저장 수행됨")

	queue_free()  # 기존 전투씬 제거

	# 맵씬 다시 표시(이건 기존에 몬스터를 마났던 씬으로 돌아가도록 나중에 만들어야함)
	var map = get_tree().root.get_node_or_null("Map_0_0")
	if map:
		map.show()
		get_tree().current_scene = map
		map.restore_camera() # 카메라 위치 복원 (이동 후 전투 들어갔던 위치)

# 플레이어가 전투에서 패배했을 때 처리.
func _on_battle_lost():
	print("☠️ 패배 연출 보여주기")
	# 1초 동안 패배 애니메이션/효과 연출할 수 있는 시간 줌
	await get_tree().create_timer(1.0).timeout
	save_companion_status()
	print("✅ 전투 패배 후 상태 저장 수행됨")

	queue_free()

	# 맵씬 다시 표시
	var map = get_tree().root.get_node_or_null("Map_0_0")
	if map:
		map.show()
		get_tree().current_scene = map
		map.restore_camera()

func save_companion_status():
	for id in Player.data.companions:
		var data = battle_TurnManager.active_companions.get(id)
		if data:
			print("💾 저장할 대상:", id, "| 현재 HP:", data.hp, "SP:", data.sp, "레벨:", data.level)
			Player.data.companion_status[id] = {
				"hp": data.hp,
				"sp": data.sp,
				"level": data.level,
				"Experience_value": data.Experience_value,
				"strength": data.strength,
				"agility": data.agility,
				"wisdom": data.wisdom,
				"luck": data.luck,
				"max_hp": data.max_hp,
				"max_sp": data.max_sp,
				"defense": data.defense,
				"sp_consumption": data.sp_consumption,
				"evasion_rate": data.evasion_rate,
				"speed": data.speed,
				"crit_rate": data.crit_rate
			}
	print("✅ 최종 저장 결과:", Player.data.companion_status)



	
# 턴 종료 버튼을 누르면 턴 매니저에게 알려줌
func _on_end_turn_button_pressed() -> void:
	battle_TurnManager.end_player_turn()

# 전투 씬 진입 후 몬스터와 동료를 세팅하고 전투를 시작
func start_battle_with_monsters(monster_ids: Array[String]) -> void:
	print("🔥 start_battle_with_monsters 호출됨! 몬스터 수:", monster_ids.size())
	display_companions()
	display_monsters(monster_ids)
	battle_TurnManager.start_battle()
