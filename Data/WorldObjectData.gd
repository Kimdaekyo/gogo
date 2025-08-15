# WorldObjectData.gd
extends Resource
class_name WorldObjectData

@export var id: String = ""
@export_multiline var description: String = ""  # 라벨에 띄울 텍스트
@export var object_image: Texture2D

@export var option_1_text: String
@export var option_2_text: String

@export var option_1_result: Dictionary  # 예: {"sp_cost": 5, "item": "potion"}
@export var option_2_result: Dictionary  # 예: {"sp_heal": 10}



# 후처리
@export var once_only: bool = true #해당 맵에서 오브젝트 한 번만 작동

@export var visual_scene: PackedScene  # 월드맵에서 보여줄 애니메이션
