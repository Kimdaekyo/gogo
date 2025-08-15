#Companion_Portrait.gd
extends Control

# 외부에서 쓸 수 있게 등록된 클래스
class_name CompanionPortrait

# 이 portrait가 어떤 동료를 나타내는지 식별하는 ID
var companion_id: String  # 이제 ID만 보유

# 동료 ID를 받아서 내부에 저장하고, HP/SP 바, 이름, 아이콘 등 정보를 UI에 표시 함수
func set_data(id: String):
	# ID 저장 및 HP/SP 정보 반영
	companion_id = id
	update_bars()

	# 현재 전투에 참여 중인 동료 정보를 TurnManager에서 가져옴
	var data = battle_TurnManager.active_companions.get(id)
	# 이름, 아이콘, 체력/마나 바 업데이트
	if data:
		$LayoutRoot/HPSP/NameLabel.text = data.name
		$LayoutRoot/PortraitIcon_Name/PortraitIcon.texture = load(data.icon_path)

		$LayoutRoot/HPSP/HPBar.max_value = data.max_hp
		$LayoutRoot/HPSP/HPBar.value = data.hp
		$LayoutRoot/HPSP/HPBar.show_percentage = false
		$LayoutRoot/HPSP/HPLabel.text = str(data.hp) + " / " + str(data.max_hp)

		$LayoutRoot/HPSP/SPBar.max_value = data.max_sp
		$LayoutRoot/HPSP/SPBar.value = data.sp
		$LayoutRoot/HPSP/SPBar.show_percentage = false
		$LayoutRoot/HPSP/SPLabel.text = str(data.sp) + " / " + str(data.max_sp)

# 이 노드의 최소 크기를 설정해서 UI가 너무 작게 줄어들지 않게 함
	self.custom_minimum_size = Vector2(120, 120)

# 클릭되었을 때 신호를 battle_scene에 전달
# 이 노드는 판단하지 않고 전투씬이 행동을 결정하도록 넘기는 구조
func _gui_input(event):
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		# ▶ 전투 UI에서 판단하도록 입력만 넘긴다
		var battle = get_tree().get_first_node_in_group("battle_ui")
		if battle:
			battle._on_companion_clicked(event, self)

# HP/SP 수치만 실시간으로 갱신
func update_bars():
	var data = battle_TurnManager.active_companions.get(companion_id, null)
	if not data: return

	$LayoutRoot/HPSP/HPBar.value = data.hp
	$LayoutRoot/HPSP/HPLabel.text = str(data.hp) + " / " + str(data.max_hp)

	$LayoutRoot/HPSP/SPBar.value = data.sp
	$LayoutRoot/HPSP/SPLabel.text = str(data.sp) + " / " + str(data.max_sp)
