# "res://Managers/MapManager.gd" 참고 : globals autoload 자동 로드
extends Node
class_name MapManager

var current_map_data: WorldMapData = null
var visited_maps := {}

func load_map(map_data: WorldMapData):
	current_map_data = map_data
	var scene = map_data.tilemap_scene.instantiate()
	get_tree().get_root().add_child(scene)

func mark_visited(map_path: String):
	visited_maps[map_path] = true

func is_visited(map_path: String) -> bool:
	return visited_maps.has(map_path)
