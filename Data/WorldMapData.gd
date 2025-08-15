class_name WorldMapData
extends Resource

@export var map_name: String
@export var tilemap_scene: PackedScene

# 몬스터
@export var selected_monster_ids: Array[String] = []
@export var random_monster_pool: Array[Dictionary] = []
@export var battle_backgrounds: Array[String] = []



# 오브젝트
@export var selected_object_ids: Array[String] = []
@export var random_object_pool: Array[Dictionary] = []

# 이벤트
@export var selected_event_ids: Array[String] = []
@export var random_event_pool: Array[Dictionary] = []
