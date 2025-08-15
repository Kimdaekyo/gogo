# res://Data/ItemData.gd
extends Resource
class_name ItemData

@export var id: String = ""
@export var name: String = "이름 없음"
@export_enum("무기", "소모품", "방어구(머리)", "방어구(몸)","방어구(신발)", "장신구", "기타") var type: String = "기타"
@export_enum("S", "A", "B", "C", "D") var rarity: String = "C"
@export_multiline var description: String = ""



# 능력치 변화
@export var strength: int = 0
@export var agility: int = 0
@export var luck: int = 0
@export var wisdom: int = 0
@export var heal: int = 0
@export var sp_heal: int = 0
@export var defense: int = 0
@export var evasion_rate: float = 0.0  #회피율
@export var crit_rate: float = 0.0  #크리티컬율
@export var escape_rate: float = 0.0  #전투중 도망확률

# 저항력
@export var status_resist: float = 0.0  #상태이상 저항
@export var fire_resist: float = 0.0
@export var ice_resist: float = 0.0
@export var poison_resist: float = 0.0
@export var lightning_resist: float = 0.0

# 특수 능력
@export var sp_cost_reduction: int = 0  #턴당 SP소모량 감소
@export var special_effect: String = "" # 설명 or 코드 ID 등

# 소지 무게 관련
@export var weight: float = 0.0  #아이템 무게
@export var max_weight_increase: int = 0  #무게 증가량
@export var inventory_slot_increase: int = 0  #인벤토리 슬롯 증가
@export_group("Stacking")
@export var amount: int = 1
@export var max_stack: int = 24
@export var stackable: bool = false  


# 카드/특성 부여
@export var card_added: Array[String] = []     # ["slash", "stab"]
@export var trait_added: Array[String] = []    # ["toughness"]

# 리소스 경로
@export var icon_path: String = ""
@export var inventory_icon: Texture2D
@export_enum("무기재료", "소모품재료", "방어구재료", "기타") var material_classification: String = "기타"
