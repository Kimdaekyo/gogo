# res://Data/PlayerState.gd
extends Resource
class_name PlayerState

@export var companions: Array[String] = []  # 동료 ID 목록
@export var companion_status: Dictionary = {} 
# 예시로jumoni": {"hp": 50,"sp": 30,"level": 1,"strength": 3,"agility": 2,	"wisdom": 1,"luck": 1}
@export var companion_cards: Dictionary = {}  # { "bin": ["slash", "guard"], "lin": ["heal"] }
@export var active_index: int = 0  # 현재 선택된 동료 인덱스
@export var gold: int = 0
@export var inventory: Inventory 
