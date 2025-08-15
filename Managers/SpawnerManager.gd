extends Node
class_name SpawnerManager

@export var monster_scene: PackedScene
@export var object_scene: PackedScene
@export var event_scene: PackedScene

var tilemap: TileMapLayer
var obstacle_layer: TileMapLayer

func setup(tilemap_ref: Node, obstacle_ref: Node):
	if tilemap_ref is TileMapLayer and obstacle_ref is TileMapLayer:
		tilemap = tilemap_ref
		obstacle_layer = obstacle_ref
	else:
		push_error("❌ TileMapLayer가 아님!")

func get_valid_tiles() -> Array[Vector2i]:
	var valid_tiles: Array[Vector2i] = []
	for tile in tilemap.get_used_cells():
		if not obstacle_layer.get_used_cells().has(tile):
			valid_tiles.append(tile)
	return valid_tiles

func spawn_monster_at(tile: Vector2i, id: String):
	var monster = monster_scene.instantiate()
	monster.set_monster_data(MonsterManager.get_monster(id))
	monster.global_position = tilemap.to_global(tilemap.map_to_local(tile))
	tilemap.get_parent().add_child(monster)

func spawn_object_at(tile: Vector2i, id: String):
	var obj = object_scene.instantiate()
	obj.set_object_data(WorldObject_Manager.get_object(id))
	obj.global_position = tilemap.to_global(tilemap.map_to_local(tile))
	tilemap.get_parent().add_child(obj)

func spawn_event_at(tile: Vector2i, id: String):
	var ev = event_scene.instantiate()
	ev.set_event_data(Event_Manager.get_event(id))
	ev.global_position = tilemap.to_global(tilemap.map_to_local(tile))
	tilemap.get_parent().add_child(ev)

func spawn_random_monsters_from_pool(pool: Array[Dictionary], count: int):
	var valid_tiles = get_valid_tiles()
	valid_tiles.shuffle()

	for i in range(min(count, valid_tiles.size())):
		var id = weighted_random_pick(pool)
		spawn_monster_at(valid_tiles[i], id)

func spawn_random_objects_from_pool(pool: Array[Dictionary], count: int):
	var valid_tiles = get_valid_tiles()
	valid_tiles.shuffle()

	for i in range(min(count, valid_tiles.size())):
		var id = weighted_random_pick(pool)
		spawn_object_at(valid_tiles[i], id)

func spawn_random_events_from_pool(pool: Array[Dictionary], count: int):
	var valid_tiles = get_valid_tiles()
	valid_tiles.shuffle()

	for i in range(min(count, valid_tiles.size())):
		var id = weighted_random_pick(pool)
		spawn_event_at(valid_tiles[i], id)

func weighted_random_pick(pool: Array[Dictionary]) -> String:
	var total_weight = 0
	for item in pool:
		for key in item.keys():
			total_weight += int(item[key])

	if total_weight <= 0:
		return ""

	var rand_pick = randi() % total_weight
	var current = 0

	for item in pool:
		for key in item.keys():
			current += int(item[key])
			if rand_pick < current:
				return key

	return ""
