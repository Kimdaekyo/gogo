#CardData.gd
extends Resource
class_name CardData

@export var id: String = ""
@export var name: String = "이름 없음"
@export_multiline var description: String = ""

# 카드 분류
@export_enum("공격", "방어", "회복", "버프", "디버프", "특수") var card_type: String = "공격"
@export var effect_resource: BaseEffect


# 자원 소비
@export var sp_cost: int = 0
@export var hp_cost: int = 0
@export var turn_cost: int = 0

# 명중 관련
@export var hit_chance: float = 1.0  # 1.0 = 100% 확률

# 공격/회복
@export var attack_min: int = 0
@export var attack_max: int = 0
@export var hit_count: int = 1
@export var heal: int = 0
@export var sp_heal: int = 0
@export var once_per_turn: bool = false  # 한 턴에 한 번만 사용할 수 있는지 여부


# 방어 및 회피
@export var defense_turns: int = 0
@export var defense_amount: int = 0
@export var evasion_turns: int = 0
@export var evasion_amount: float = 0.0

# 효과
@export var buff_effect: Array[String] = []
@export var debuff_effect: Array[String] = []
@export var status_effect: String = ""
@export var status_chance: float = 0.0
@export var critical_chance: float = 0.1

@export var special_effect: String = ""

# 타겟 범위
@export_enum("단일", "전체", "무작위") var target_scope: String = "단일"

# 아이콘
@export var icon_path: String = ""
@export var effect_scene_path: String = ""  # 예: res://Effects/slash_effect.tscn
