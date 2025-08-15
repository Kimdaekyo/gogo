extends Resource
class_name MonsterData

@export var id: String = ""
@export var name: String = "이름 없음"
@export_enum("야수", "언데드", "슬라임", "기계", "보스", "기타") var type: String = "야수"
@export_multiline var description: String = ""

# 기본 능력치
@export var level: int = 1
@export var strength: int = 0
@export var agility: int = 0
@export var luck: int = 0
@export var wisdom: int = 0
@export var iconsize: int = 1
@export var max_hp: int = 100
@export var hp: int = 100
@export var max_sp: int = 50
@export var sp: int = 50
@export var defense: int = 0
@export var sp_consumption: int = 2
var sp_turn_remaining: int = 0
@export var evasion_rate: float = 0.0
@export var crit_rate: float = 0.1

# 속성 관련
@export_enum("무속성", "불", "얼음", "독", "전기") var element: String = "무속성"
@export var weakness: Array[String] = []  # ex: ["불", "빛"]

# 전투 데이터
@export var cards: Array[String] = []         # ex: ["claw", "bite"]
@export var drop_items: Array[String] = []    # ex: ["magic_stone", "beast_fang"]
@export var drop_rates: Array[float] = []     # ex: [0.5, 0.25] (순서 일치)
@export var gold: int = 10
@export var Experience_plus: int = 1
# 시각적 정보
@export var icon_path: String = ""            # 몬스터 얼굴 아이콘 (UI용)
@export var die_icon_path: String = ""        # 몬스터 죽음 아이콘
@export var world_icon_path: String = ""      # 월드맵에서 아이콘
@export var world_visual_scene: PackedScene  # 애니메이션 오브젝트

# 지역 등장 정보
@export var spawn_regions: Array[String] = []  # 예: ["0_0", "1_0"]
