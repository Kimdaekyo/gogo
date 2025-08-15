#"res://addons/SwiftInv/Scripts/InventoryItem.gd"
@icon("res://addons/SwiftInv/Icons/InventoryItem.svg")
class_name InventoryItem
extends Resource

# 아이템 정보
@export var id: String = ""
@export var name: String = "이름 없음"
@export_enum("무기", "소모품", "방어구(머리)", "방어구(몸)", "방어구(신발)", "장신구", "기타") var type: String = "기타"
@export_enum("S", "A", "B", "C", "D") var rarity: String = "C"
@export_multiline var description: String = ""
@export var texture: Texture2D = null

# 능력치 변화
@export var strength: int = 0
@export var agility: int = 0
@export var luck: int = 0
@export var wisdom: int = 0
@export var heal: int = 0
@export var sp_heal: int = 0
@export var defense: int = 0
@export var evasion_rate: float = 0.0
@export var crit_rate: float = 0.0
@export var escape_rate: float = 0.0

# 저항력
@export var status_resist: float = 0.0
@export var fire_resist: float = 0.0
@export var ice_resist: float = 0.0
@export var poison_resist: float = 0.0
@export var lightning_resist: float = 0.0

# 특수 능력
@export var sp_cost_reduction: int = 0
@export var special_effect: String = ""

# 무게 및 슬롯 영향
@export var weight: float = 0.0
@export var max_weight_increase: int = 0
@export var inventory_slot_increase: int = 0

# 스택 관련
@export_group("Stacking")
@export var amount: int = 1
@export var max_stack: int = 24
@export var stackable: bool = false

# 특성
@export var card_added: Array[String] = []
@export var trait_added: Array[String] = []

# 아이콘
@export var icon_path: String = ""
@export var inventory_icon: Texture2D = null
@export_enum("무기재료", "소모품재료", "방어구재료", "기타") var material_classification: String = "기타"
