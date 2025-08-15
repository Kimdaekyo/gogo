# LevelManager.gd (AutoLoad로 등록)
extends Node
class_name LevelManager

# key: 레벨, value: 해당 레벨로 올라가기 위한 누적 경험치
var level_thresholds := {
	1: 0,
	2: 10,
	3: 100,
	4: 500,
	5: 1000,
	6: 3000,
	7: 10000,
}

func check_level_up(companion: CompanionData) -> void:
	var current_level = companion.level
	var current_exp = companion.Experience_value

	while true:
		var next_level = current_level + 1
		if not level_thresholds.has(next_level):
			break

		var required_exp = level_thresholds[next_level]
		if current_exp < required_exp:
			break

		current_level = next_level
		companion.level = current_level
		var portrait = _find_portrait_by_id(companion.id)
		if portrait:
			_show_level_up_effect(portrait)
		print("⬆️ 레벨업!", companion.name, "➡️ Lv", current_level)

		# 직업 성장 적용
		var job_id = companion.job
		print("🎖️ 직업 ID:", job_id)
		print("📦 jobs 목록에 포함?", Job_Manager.jobs.has(job_id))
		print("📦 Job_Manager 전체 목록:", Job_Manager.jobs.keys())  # 👈 전체 목록 출력

		var job_data = Job_Manager.get_job(job_id)
		if job_data:
			print("📦 job_data 확인:", job_data)
			print("📊 직업 능력치 증가 수치:",
				"STR+", job_data.strength_plus,
				"AGI+", job_data.agility_plus,
				"WIS+", job_data.wisdom_plus,
				"LUCK+", job_data.luck_plus,
				"HP+", job_data.max_hp_plus,
				"SP+", job_data.max_sp_plus,
				"DEF+", job_data.defense_plus,
				"SPC+", job_data.sp_consumption_plus,
				"EVA+", job_data.evasion_rate_plus,
				"SPD+", job_data.speed_plus,
				"CRT+", job_data.crit_rate_plus
			)

			# 실제 증가 적용
			companion.strength += job_data.strength_plus
			companion.agility += job_data.agility_plus
			companion.wisdom += job_data.wisdom_plus
			companion.luck += job_data.luck_plus
			companion.max_hp += job_data.max_hp_plus
			companion.max_sp += job_data.max_sp_plus
			companion.defense += job_data.defense_plus
			companion.sp_consumption += job_data.sp_consumption_plus
			companion.evasion_rate += job_data.evasion_rate_plus
			companion.speed += job_data.speed_plus
			companion.crit_rate += job_data.crit_rate_plus

			print("✅ 능력치 적용 후:",
				"STR:", companion.strength,
				"AGI:", companion.agility,
				"WIS:", companion.wisdom,
				"LUCK:", companion.luck,
				"MAX_HP:", companion.max_hp,
				"MAX_SP:", companion.max_sp,
				"DEF:", companion.defense,
				"SP_CONSUMPTION:", companion.sp_consumption,
				"EVA_RATE:", companion.evasion_rate,
				"SPEED:", companion.speed,
				"CRIT:", companion.crit_rate
			)
		else:
			push_warning("❗직업 데이터 없음 또는 get_job 오류: " + job_id)


func get_level_from_exp(exp: int) -> int:
	var level := 1
	for lvl in level_thresholds.keys():
		if exp >= level_thresholds[lvl]:
			level = lvl
		else:
			break
	return level

func get_next_level_exp(current_level: int) -> int:
	return level_thresholds.get(current_level + 1, -1)  # 다음 레벨이 없으면 -1 반환

func _show_level_up_effect(target_node: Node) -> void:
	var effect_scene = preload("res://Template/effect/levelup/levelup.tscn")
	var effect = effect_scene.instantiate()
	
	# 타겟 노드 위에 추가 (예: 포트레잇 위)
	target_node.add_child(effect)
	effect.global_position = target_node.global_position
	
	# 자동 제거를 위해 애니메이션 재생 후 타이머로 삭제
	await get_tree().create_timer(1.5).timeout  # 애니메이션 길이에 맞춰 조절
	if is_instance_valid(effect):
		effect.queue_free()

func _find_portrait_by_id(companion_id: String) -> Node:
	var scene = get_tree().current_scene
	var panel := scene.get_node_or_null("CompanionPanel")
	if not panel:
		push_warning("❌ CompanionPanel을 찾을 수 없음")
		return null

	for slot in panel.get_children():
		for child in slot.get_children():
			if child is CompanionPortrait and child.companion_id == companion_id:
				return child

	push_warning("❌ 해당 ID의 포트레잇을 찾을 수 없음: " + companion_id)
	return null
