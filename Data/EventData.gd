extends Resource
class_name EventData

# 📌 메타 정보
@export var id: String
@export_multiline var description: String

@export_enum("선택지", "퀴즈", "전투", "아이템", "회복", "이동", "복합") var event_type: String

# 📸 연출 정보
@export var banner_image: Texture2D                # 이벤트에 표시할 큰 이미지
@export var background_music: AudioStream          # 특정 이벤트 전용 배경 음악
@export var ambient_sound: AudioStream             # 사운드 효과 (예: 으스스한 바람 소리)
@export var voice_clip: AudioStream                # 대사 음성 클립 (있다면)
@export var visual_scene: PackedScene              # 월드에 표시할 애니메이션 씬

# 선택지용
@export var choices: Array[String] = []
@export var result_ids: Array[String] = []

# 퀴즈용
@export var quiz_questions: Array[String] = []
@export var quiz_answers: Array[String] = []

# 전투 or 이동
@export var monster_ids: Array[String] = []
@export var destination_map: String = ""
@export var spawn_position: Vector2 = Vector2.ZERO

# 보상
@export var item_ids: Array[String] = []
@export var hp_change: int = 0
@export var sp_change: int = 0

# 후처리
@export var once_only: bool = true
