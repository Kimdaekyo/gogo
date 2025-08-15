#battleTurnManager.gd 참고 : globals autoload 자동 로드
extends Node
class_name BattleTurnManager

# 전투 턴이 플레이어 턴인지, 적 턴인지 구분하는 열거형
enum Phase { PLAYER, ENEMY }
# 기본은 플레이어부터 시작.
var current_phase: Phase = Phase.PLAYER

# 현재 턴 수 (1턴, 2턴... 증가)
var turn_index := 0
# 실제 전투에 참여하는 동료들 정보 저장소
var active_companions: Dictionary = {}

# 전투 씬에서 연결해서, UI나 흐름 제어
signal player_turn_started
signal enemy_turn_started
signal battle_won
signal battle_lost

# 턴 인덱스를 초기화하고 플레이어 턴부터 시작
func start_battle():
	print("🚀 TurnManager - start_battle 실행")
	turn_index = 1
	_start_player_turn()


func _start_player_turn():
	current_phase = Phase.PLAYER
	turn_index += 1 # 턴 증가

	used_once_cards.clear()  # 턴당 1회 제한 카드 기록을 초기화

	# 🔥 각 동료의 턴당 SP 사용량을 초기화
	for id in active_companions:
		var companion = active_companions[id]
		if companion:
			companion.sp_turn_remaining = companion.sp_consumption
			print("🔄 [%s] 턴당 SP 초기화: %d" % [companion.name, companion.sp_turn_remaining])

	emit_signal("player_turn_started") # 신호를 쏴서 UI를 열 수 있게 함
	print("▶ 턴 %d - 플레이어 턴 시작" % turn_index)



# 버튼 클릭 등으로 턴을 종료할 때 호출
func end_player_turn():
	print("⏭️ 플레이어 턴 종료")
	await get_tree().create_timer(0.5).timeout # 0.5초 후 적 턴 시작
	_start_enemy_turn()


func _start_enemy_turn():
	current_phase = Phase.ENEMY  # 적 턴으로 설정

	# 🔋 몬스터도 SP 턴 사용량 초기화
	var monsters = get_monsters_in_battle()
	for monster in monsters:
		if monster.monster_data:
			monster.monster_data.sp_turn_remaining = monster.monster_data.sp_consumption
			print("👹 %s: 턴당 SP 사용 가능량 초기화 = %d" % [monster.monster_data.name, monster.monster_data.sp_turn_remaining])

	emit_signal("enemy_turn_started")
	print("👾 적 턴 시작")
	await _run_enemy_actions()
	_start_player_turn()


# 몬스터 리스트를 순회하며 .act() 실행
func _run_enemy_actions():
	var monsters = get_monsters_in_battle()
	for monster in monsters:
		if not is_instance_valid(monster): continue
		await monster.act()
		await get_tree().create_timer(0.5).timeout

	# 적 행동 끝나면 전투가 끝났는지 체크
	if is_battle_over():
		return

# 전투 중 승리 또는 패배 조건을 검사하고 시그널을 발생하는 함수
func is_battle_over() -> bool:
	var monsters = get_monsters_in_battle() # 현재 살아 있는 몬스터 목록을 가져옴.
	print("⚠ is_battle_over() 호출됨. 몬스터 수:", monsters.size())
	for m in monsters:
		print("👾 몬스터 상태:", m.monster_data.name, m.monster_data.hp)

	var companions = get_companions_in_battle() # 현재 전투에 참여한 아군 목록을 가져옴.
	for c in companions:
		if c is CompanionPortrait:
			var data = battle_TurnManager.active_companions.get(c.companion_id)
			if data:
				print("🧑 동료 상태:", data.name, data.hp)

# 모든 몬스터의 HP가 0 이하인지 검사 → 승리 조건
	var all_monsters_dead = monsters.all(func(m): m.monster_data.hp <= 0)
	# 모든 아군의 HP가 0 이하인지 검사 → 패배 조건
	# CompanionPortrait 컴포넌트는 각 동료의 GUI 슬롯을 의미하며, 그 안에 동료 ID 정보가 들어있어. 이부분
	var all_allies_dead = companions.all(func(c):
		c is CompanionPortrait and battle_TurnManager.active_companions.get(c.companion_id).hp <= 0
	)

# 조건 만족 시 battle_won 또는 battle_lost 시그널을 발생
	if all_monsters_dead:
		print("🏆 전투 승리 조건 만족!")
		emit_signal("battle_won")
		return true
	elif all_allies_dead:
		print("💀 전투 패배 조건 만족!")
		emit_signal("battle_lost")
		return true

	return false


# 현재 씬에서 살아있는 몬스터 노드만 필터링해서 리턴
func get_monsters_in_battle() -> Array:
	var scene = get_tree().current_scene
	if not scene:
		return []

	var monster_container = scene.get_node_or_null("MonsterDisplay")
	if not monster_container:
		print("❌ MonsterDisplay 찾을 수 없음")
		return []

	var result: Array = []
	for child in monster_container.get_children():
		var data = child.get("monster_data")
		print("🧪 몬스터 체크: ", child.name, " | meta:", child.get_meta("monster_data_check", false), " | data:", data, " | hp:", data.hp if data else "null")

		if child.has_meta("monster_data_check") and data and data.hp > 0:
			result.append(child)

	print("📦 전투에 포함된 몬스터 수:", result.size())
	return result


# 전투에 참여 중인 동료 UI 노드들(CompanionPortrait)을 반환
func get_companions_in_battle() -> Array:
	var scene = get_tree().current_scene
	if not scene: return []
	var comp_container = scene.get_node_or_null("CompanionPanel")
	if not comp_container: return []

	# CompanionSlot1~4의 하위에 있는 portrait들을 가져오기
	var result: Array = []
	for slot in comp_container.get_children():
		for child in slot.get_children():
			if child.has_method("set_data"):
				result.append(child)
	return result

# 각 동료가 이번 턴에 사용한 once_per_turn 카드 ID를 기록하는 딕셔너리
var used_once_cards := {}  # {"jumoni": ["heal", "shield"], "lin": ["guard"]}
