#TraitData.gd
extends Resource
class_name TraitData

@export var id: String = ""
@export var name: String = "이름 없음"
@export_multiline var description: String = ""
@export_enum("S", "A", "B", "C", "D") var rank: String = "C"

# 고정 능력치 보정
@export var strength: int = 0
@export var agility: int = 0
@export var luck: int = 0
@export var wisdom: int = 0
@export var hp: int = 0
@export var sp: int = 0
@export var defense: int = 0

# 퍼센트 기반 능력치 보정
@export var strength_percentage: float = 0.0   # ex: 0.2 = +20%
@export var agility_percentage: float = 0.0
@export var luck_percentage: float = 0.0
@export var wisdom_percentage: float = 0.0
@export var hp_percentage: float = 0.0
@export var sp_percentage: float = 0.0
@export var attack_percentage: float = 0.0
@export var defense_percentage: float = 0.0

# 속성 저항
@export var fire_resist: float = 0.0
@export var ice_resist: float = 0.0
@export var poison_resist: float = 0.0
@export var lightning_resist: float = 0.0

# 기타
@export var special_effect: String = ""
@export var card_added: Array[String] = []  # 특성으로 부여되는 카드
@export var icon_path: String = ""          # 특성 아이콘 경로
