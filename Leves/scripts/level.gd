extends Node2D

@onready var maps_root: Node2D = get_node_or_null("Maps") as Node2D

var current_map: Node2D = null
var start_map: Node2D = null

signal TileMapBoundsChanged(bounds: Array[Vector2])

var current_tilemap_bounds: Array[Vector2] = []
var current_player_bounds: Array[Vector2] = []


func _ready() -> void:
	randomize()

	add_to_group("level_controller")

	PlayerManager.set_as_parent(self)

	setup_start_map()
	move_player_to_current_map_spawn()


func ChangeMapBounds(camera_bounds: Array[Vector2], player_bounds: Array[Vector2]) -> void:
	current_tilemap_bounds = camera_bounds
	current_player_bounds = player_bounds

	TileMapBoundsChanged.emit(camera_bounds)


func ChangeTilemapBounds(bounds: Array[Vector2]) -> void:
	current_tilemap_bounds = bounds
	current_player_bounds = bounds

	TileMapBoundsChanged.emit(bounds)


func setup_start_map() -> void:
	var maps: Array[Node2D] = get_level_maps()

	if maps.is_empty():
		push_warning("Maps 底下沒有任何 Node2D")
		return

	for level_map: Node2D in maps:
		if level_map.has_method("deactivate_map"):
			level_map.deactivate_map()

	start_map = find_start_map(maps)

	if start_map == null:
		push_warning("沒有設定 is_start_map，改用第一張 Node2D 當起始地圖")
		start_map = maps[0]

	current_map = start_map

	if current_map.has_method("activate_map"):
		current_map.activate_map()

	print("Start Map: ", current_map.get_map_label())


func transition_to_random_map() -> void:
	if pick_random_map_without_start_map():
		move_player_to_current_map_spawn()


func pick_random_map_without_start_map() -> bool:
	var maps: Array[Node2D] = get_level_maps()

	if maps.is_empty():
		push_warning("Maps 底下沒有任何 Node2D")
		return false

	var candidates: Array[Node2D] = []

	for level_map: Node2D in maps:
		if level_map == start_map:
			continue

		if level_map == current_map:
			continue

		candidates.append(level_map)

	if candidates.is_empty():
		push_warning("沒有可抽選的隨機地圖。請確認除了起始地圖外，至少還有兩張隨機地圖")
		return false

	var selected_map: Node2D = candidates.pick_random()

	for level_map: Node2D in maps:
		if level_map.has_method("deactivate_map"):
			level_map.deactivate_map()

	current_map = selected_map

	if current_map.has_method("activate_map"):
		current_map.activate_map()

	print("Selected Random Map: ", current_map.get_map_label())
	return true


func move_player_to_current_map_spawn() -> void:
	if current_map == null:
		push_warning("current_map 是 null，不能移動玩家")
		return

	if not current_map.has_method("get_player_spawn_position"):
		push_warning("current_map 沒有 get_player_spawn_position()")
		return

	var spawn_position: Vector2 = current_map.get_player_spawn_position()

	PlayerManager.set_player_position(spawn_position)

	print("Move Player To: ", spawn_position)


func get_level_maps() -> Array[Node2D]:
	var result: Array[Node2D] = []
	# Area01 的地圖是直接子節點；Playground 使用 Maps 容器。
	var container: Node = maps_root if maps_root != null else self
	for child: Node in container.get_children():
		if (child is Node2D and child.has_method("activate_map")
			and child.has_method("deactivate_map") and child.has_method("get_map_label")
			and child.has_method("get_player_spawn_position")):
			result.append(child as Node2D)

	return result


func find_start_map(maps: Array[Node2D]) -> Node2D:
	for level_map: Node2D in maps:
		if "is_start_map" in level_map and level_map.is_start_map:
			return level_map

	return null
