#CompanionData.gd
extends Resource
class_name CompanionData

@export var id: String = ""
@export var name: String = "이름 없음"
@export_enum("S", "A", "B", "C", "D") var rank: String = "C"
@export var job: String = "warrior"  # 또는 전사, 마법사, 도적 등의 문자열 키
@export_multiline var description: String = ""

# 기본 능력치
@export var level: int = 1
@export var strength: int = 0
@export var agility: int = 0
@export var luck: int = 0
@export var wisdom: int = 0
@export var max_hp: int = 100
@export var hp: int = 100
@export var max_sp: int = 50
@export var sp: int = 50
@export var defense: int = 0
@export var sp_consumption: int = 10
var sp_turn_remaining: int = 0  # 턴 당 사용할 수 있는 남은 SP
@export var evasion_rate: float = 0.0
@export var speed: float = 0.0
@export var crit_rate: float = 0.1

# 전투 관련
@export var card_added: Array[String] = []   # ex: ["slash", "guard"]
@export var trait_added: Array[String] = []  # ex: ["toughness"]
@export var Experience_value: int = 0

# 속성 관련
@export_enum("무속성", "불", "얼음", "독", "전기") var element: String = "무속성"
@export var weakness: Array[String] = []  # ex: ["불", "빛"]

# 초상화
@export var icon_path: String = ""  # ex: "res://Assets/Portraits/jumoni.png"
