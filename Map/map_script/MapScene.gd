# MapScene.gd
extends Node2D
class_name MapScene

@export var player_scene: PackedScene
@onready var tilelayer := $basetile  # TileMapLayer 직접 사용
@onready var spawn_point := $PlayerSpawn
@onready var inventory_ui := preload("res://Data/Inventories/Inventory_scene1.tscn").instantiate()
@onready var container := $InventoryContainer


var player: Node2D = null
var move_target: Vector2
var world_data: WorldMapData
var is_active := true

func toggle_inventory():
	inventory_ui.visible = !inventory_ui.visible

	if inventory_ui.visible:
		# 👇 플레이어 기준으로 UI 위치 조정
		var offset := Vector2(0, -300)
		inventory_ui.global_position = player.global_position + offset



func _ready():
	set_process_input(true)
	$CanvasLayer/MoveDialog.hide()
	spawn_player()
	add_to_group("map_scene")
	
# 인벤토리 연결
	add_child(inventory_ui)
	inventory_ui.visible = false
	
	var container := inventory_ui.get_node("InventoryContainer")
	if container:
		container.inventory = Player.data.inventory
	else:
		push_error("❌ InventoryContainer 노드를 찾을 수 없습니다!")

	InputKey_Manager.inventory_toggled.connect(toggle_inventory)


	world_data = find_own_map_data()
	if not world_data:
		push_error("❌ 이 씬과 연결된 WorldMapData가 없습니다.")
		return

	# ✅ 장애물 레이어와 바닥 타일맵 설정
	Spawner_Manager.setup($basetile, $x)

	# ✅ 중복 생성 방지 - 방문 기록 검사
	var map_path = get_scene_file_path()
	if not Map_Manager.visited_maps.has(map_path):
		Spawner_Manager.spawn_random_monsters_from_pool(world_data.random_monster_pool, 10)
		Spawner_Manager.spawn_random_objects_from_pool(world_data.random_object_pool, 10)
		Spawner_Manager.spawn_random_events_from_pool(world_data.random_event_pool, 10)
		Map_Manager.visited_maps[map_path] = true
	else:
		print("📌 이미 방문한 맵. 몬스터 재스폰 생략")

	initialize_world_monsters(world_data)
	initialize_world_objects(world_data)
	initialize_world_events(world_data)

	# ✅ 이 씬을 다시 current_scene으로 지정 (전투 후 복귀 위해)
	get_tree().current_scene = self
	$world_Player/Camera2D.enabled = true
	$world_Player/Camera2D.make_current()

func find_own_map_data() -> WorldMapData:
	var files = DirAccess.get_files_at("res://Map/map_scene/")
	for file_name in files:
		if not file_name.ends_with(".tres"):
			continue
		var data = load("res://Map/map_scene/" + file_name)
		if data is WorldMapData and data.tilemap_scene.resource_path == get_scene_file_path():
			print("✅ 연결된 WorldMapData 찾음:", file_name)
			print("🎯 비교 경로:", data.tilemap_scene.resource_path, "vs", get_scene_file_path())
			return data
	return null



func spawn_player():
	if player_scene:
		player = player_scene.instantiate()
		player.global_position = spawn_point.global_position
		add_child(player)

@onready var obstacle_layer := $x  # 장애물 타일맵 노드

func _input(event):
	if not is_active:
		return  # 👈 전투 중이면 입력 무시

	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		var mouse_pos = tilelayer.get_global_mouse_position()
		var local_pos = tilelayer.to_local(mouse_pos)
		var clicked_tile: Vector2i = tilelayer.local_to_map(local_pos)

		if obstacle_layer.get_used_cells().has(clicked_tile):
			print("🚫 이동할 수 없는 타일입니다.")
			return

		if not tilelayer.get_used_cells().has(clicked_tile):
			print("❌ 타일 없음")
			return

		# ✅ 헥사 거리 기준 검사
		var player_tile: Vector2i = tilelayer.local_to_map(tilelayer.to_local(player.global_position))
		var dist = hex_distance(clicked_tile, player_tile)
		if dist > 1:
			print("🚫 한 칸 이상은 이동할 수 없습니다.")
			return

		var tile_center = tilelayer.map_to_local(clicked_tile)
		var global_center = tilelayer.to_global(tile_center)

		debug_show_tile_center(global_center)
		show_move_dialog(global_center)


func hex_distance(a: Vector2i, b: Vector2i) -> int:
	var dx = a.x - b.x
	var dy = a.y - b.y
	var dz = -a.x - a.y - (-b.x - b.y)
	return max(abs(dx), abs(dy), abs(dz))


func debug_show_tile_center(pos: Vector2):
	var marker := ColorRect.new()
	marker.color = Color.YELLOW
	marker.size = Vector2(10, 10)
	marker.position = pos - marker.size / 2
	add_child(marker)

func show_move_dialog(tile_center: Vector2):
	move_target = tile_center
	var dialog := $CanvasLayer/MoveDialog

	if not dialog.is_connected("confirmed", Callable(self, "_on_move_confirmed")):
		dialog.connect("confirmed", Callable(self, "_on_move_confirmed"))

	dialog.dialog_text = "여기로 이동할까요?"
	dialog.popup_centered()

func _on_move_confirmed():
	if player:
		var tween := create_tween()
		tween.tween_property(player, "global_position", move_target, 0.5).set_trans(Tween.TRANS_SINE)
		await tween.finished

func is_walkable_tile(tile_pos: Vector2i) -> bool:
	var tile_data = tilelayer.get_cell_tile_data(0, tile_pos)  # 레이어 0
	if tile_data == null:
		return false

	var collision_layer = tile_data.get_collision_layer()
	return (collision_layer & (1 << 1)) == 0  # 예: 2번 레이어는 못 지나감

func initialize_world_monsters(map_data: WorldMapData):
	# 🎲 랜덤 몬스터
	for monster in get_tree().get_nodes_in_group("world_monster_random"):
		var id = weighted_random_pick(map_data.random_monster_pool)
		var data = MonsterManager.get_monster(id)
		if data and monster is WorldMonster:
			monster.set_monster_data(data)
			# ✅ 시그널 연결 확인
			if not monster.body_entered.is_connected(monster._on_body_entered):
				monster.body_entered.connect(monster._on_body_entered)

	# ✅ 선택 몬스터
	var ids = map_data.selected_monster_ids
	var nodes = get_tree().get_nodes_in_group("world_monster_selected")
	for i in range(min(ids.size(), nodes.size())):
		var id = ids[i]
		var data = MonsterManager.get_monster(id)
		if data and nodes[i] is WorldMonster:
			nodes[i].set_monster_data(data)
			if not nodes[i].body_entered.is_connected(nodes[i]._on_body_entered):
				nodes[i].body_entered.connect(nodes[i]._on_body_entered)


func initialize_world_objects(map_data: WorldMapData):
	var selected_ids = map_data.selected_object_ids
	var pool = map_data.random_object_pool

	# 🎲 랜덤 오브젝트 처리
	for obj in get_tree().get_nodes_in_group("world_object_random"):
		var id = weighted_random_pick(pool)
		var data = WorldObject_Manager.get_object(id)
		if data:
			obj.set_object_data(data)

	# ✅ 선택형 오브젝트 처리
	var selected_nodes = get_tree().get_nodes_in_group("selective_world_object")
	for i in selected_nodes.size():
		var id = selected_ids[i] if i < selected_ids.size() else ""
		if id != "":
			var data = WorldObject_Manager.get_object(id)
			if data:
				selected_nodes[i].set_object_data(data)


func initialize_world_events(map_data: WorldMapData):
	var selected_ids = map_data.selected_event_ids
	var pool = map_data.random_event_pool

	# 🎲 랜덤 이벤트
	for node in get_tree().get_nodes_in_group("world_event_random"):
		var id = weighted_random_pick(pool)
		var data = Event_Manager.get_event(id)
		if data:
			node.set_event_data(data)

	# ✅ 선택 이벤트
	var nodes = get_tree().get_nodes_in_group("selective_world_event")
	for i in range(min(nodes.size(), selected_ids.size())):
		var id = selected_ids[i]
		var data = Event_Manager.get_event(id)
		if data:
			nodes[i].set_event_data(data)


func start_battle(main_monster_id: String):
	is_active = false  # 🔒 맵 입력 차단
	print("🎯 전투 준비 중, 고정 몬스터:", main_monster_id)

	# ✅ 기존 전투 씬이 남아있다면 제거
	var old_battle = get_tree().root.get_node_or_null("BattleScene")
	if old_battle:
		old_battle.queue_free()

	# ✅ 카메라 끄기, 맵 숨기기
	$world_Player/Camera2D.enabled = false
	hide()

	# ✅ 랜덤 몬스터 수, 중복 허용
	var pool: Array[Dictionary] = world_data.random_monster_pool
	if pool.is_empty():
		return

	var total_count := randi_range(1, 5)
	var monster_ids: Array[String] = [main_monster_id]

	while monster_ids.size() < total_count:
		var pick = weighted_random_pick(pool)
		monster_ids.append(pick)

	# ✅ 전투 씬 로드 및 실행
	var battle_scene := preload("res://scene/battle_scene.tscn").instantiate()
	battle_scene.name = "BattleScene"  # 필수: 기존 전투씬 탐지 위해 이름 지정
	get_tree().root.add_child(battle_scene)
	get_tree().current_scene = battle_scene

	battle_scene.set_battle_background(world_data.battle_backgrounds)
	battle_scene.start_battle_with_monsters(monster_ids)


func restore_camera():
	if $world_Player/Camera2D:
		$world_Player/Camera2D.enabled = true
		$world_Player/Camera2D.make_current()
	is_active = true

func weighted_random_pick(pool: Array[Dictionary]) -> String:
	var total_weight = 0
	for entry in pool:
		total_weight += int(entry.get("weight", 1))

	var rand = randi() % total_weight
	for entry in pool:
		rand -= int(entry.get("weight", 1))
		if rand < 0:
			return entry.get("id", "")
	return pool[0].get("id", "")
