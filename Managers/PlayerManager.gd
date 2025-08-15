# res://Managers/PlayerManager.gd 참고 : globals autoload 자동 로드
extends Node
class_name PlayerManager

var data: PlayerState

func _ready():
	data = load("res://Data/PlayerStateData.tres")

func get_companions() -> Array[String]:
	return data.companions

func get_cards_for(id: String) -> Array[String]:
	var cards = data.companion_cards.get(id, [])
	var result: Array[String] = []
	for c in cards:
		if typeof(c) == TYPE_STRING:
			result.append(c)
	return result

# 동료 ID는 있는데, hp/sp 정보가 없으면 CompanionData에서 자동으로 초기값을 받아 companion_status에 추가
func ensure_companion_status():
	for id in data.companions:
		if not data.companion_status.has(id):
			var base = CompanionManager.get_companion(id)
			if base:
				data.companion_status[id] = {
					"hp": base.hp,
					"sp": base.sp
				}
