# CardHandArea.gd
extends Control
# card_scene은 인스턴스화할 카드 UI (CardSlot.tscn)
@export var card_scene: PackedScene
# 현재 보드에 추가된 카드 노드들을 리스트로 추적하기 위한 배열
var cards := []

func add_card(data: CardData):
	var card = card_scene.instantiate() # 프리팹 인스턴스 생성
	card.set_data(data)   # 카드 정보 바인딩
	add_child(card)   # 화면에 추가
	cards.append(card)   # 추적 리스트에도 추가
	return card  


# 카드 여러 개를 순차적으로 추가한 후, 한 프레임 뒤에 정렬을 실행
# 아직 생성 중인 카드에 Tween을 주면 오류가 발생할 수 있기 때문
func update_layout_after_all_added():
	await get_tree().process_frame  
	update_layout()

# 나중에 동료한테서 카드가 등장하는 모션을 여기서 수정
# 카드들을 가운데를 기준으로 양쪽에 배치하고, 살짝 회전시켜서 부채꼴 모양을 만드는 함수
func update_layout():
	var total = cards.size()  # 카드 수
	var center = total / 2.0  # 중간 인덱스 계산
	var max_rot = 20
	var sep = 150  # 카드들 사이의 수평 간격
	for i in total:
		var c = cards[i]
		if not is_instance_valid(c):
			continue
		var offset = i - center  # 각 카드의 위치를 중심 기준으로 얼마나 좌우에 놓을지
		# 카드가 이동할 위치. 아래로 휘어진 듯한 곡선 배치를 위해 Y에 abs(offset)을 씀.
		var target_pos = Vector2(offset * sep, abs(offset + 0.5) * 8)
		var rot_deg = (offset + 0.5) / total * max_rot # 카드의 회전 각도.
		# position과 rotation을 부드럽게 이동
		var tween = get_tree().create_tween()
		tween.tween_property(c, "position", target_pos, 0.15)
		tween.tween_property(c, "rotation_degrees", rot_deg, 0.15)

# 모든 카드 노드를 메모리에서 제거하고, cards 리스트도 초기화
func clear_cards():
	for c in cards:
		c.queue_free()
	cards.clear()
