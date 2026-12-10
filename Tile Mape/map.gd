
extends Node2D

@export var is_start_map: bool = false
@export var map_id: String = ""

@export var camera_bounds_layer_path: NodePath = ^"Drawings/Wall"
@export var player_bounds_layer_path: NodePath = ^"Drawings/Floor"
@export var player_spawn_path: NodePath = ^"PlayerSpawn"

@export var camera_bounds_padding: Vector2 = Vector2.ZERO
@export var player_padding: float = 48.0


func get_map_label() -> String:
	if map_id.is_empty():
		return name

	return map_id


func activate_map() -> void:
	show()
	process_mode = Node.PROCESS_MODE_INHERIT

	send_bounds_to_camera()

	for enemy in get_tree().get_nodes_in_group("Enemy"):
		if not is_ancestor_of(enemy):
			continue

		if enemy.has_method("respawn"):
			enemy.respawn()
		else:
			push_warning(enemy.name + " 在 Enemy group 裡，但沒有 respawn()")


func deactivate_map() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_DISABLED


func get_player_spawn_position() -> Vector2:
	var spawn_node: Node2D = get_node_or_null(player_spawn_path) as Node2D

	if spawn_node == null:
		spawn_node = find_child("PlayerSpawn", true, false) as Node2D

	if spawn_node == null:
		push_warning(name + " 找不到 PlayerSpawn，改用地圖根節點位置")
		return global_position

	return spawn_node.global_position


func send_bounds_to_camera() -> void:
	var camera_layer: TileMapLayer = get_tilemap_layer(camera_bounds_layer_path, "Wall")
	var player_layer: TileMapLayer = get_tilemap_layer(player_bounds_layer_path, "Floor")

	if camera_layer == null:
		push_warning(name + " 找不到相機邊界 TileMapLayer：" + str(camera_bounds_layer_path))
		return

	if player_layer == null:
		push_warning(name + " 找不到玩家邊界 TileMapLayer：" + str(player_bounds_layer_path))
		return

	var camera_bounds: Array[Vector2] = get_world_bounds_from_layer(
		camera_layer,
		camera_bounds_padding
	)

	var player_world_bounds: Array[Vector2] = get_world_bounds_from_layer(
		player_layer,
		Vector2.ZERO
	)

	if camera_bounds.size() < 2:
		push_warning(name + " 相機邊界資料不足")
		return

	if player_world_bounds.size() < 2:
		push_warning(name + " 玩家邊界資料不足")
		return

	var player_bounds: Array[Vector2] = [
		player_world_bounds[0] + Vector2(player_padding, player_padding),
		player_world_bounds[1] - Vector2(player_padding, player_padding)
	]

	if player_bounds[1].x <= player_bounds[0].x or player_bounds[1].y <= player_bounds[0].y:
		push_warning(name + " 玩家邊界錯誤，player_padding 可能太大")
		return

	LevelManager.ChangeMapBounds(camera_bounds, player_bounds)

	print("Camera Bounds From ", name, ": ", camera_bounds[0], " -> ", camera_bounds[1])
	print("Player Bounds From ", name, ": ", player_bounds[0], " -> ", player_bounds[1])


func get_tilemap_layer(layer_path: NodePath, fallback_name: String) -> TileMapLayer:
	var path_text: String = str(layer_path)

	if path_text != "" and path_text != ".":
		var layer_from_path: TileMapLayer = get_node_or_null(layer_path) as TileMapLayer

		if layer_from_path != null:
			return layer_from_path

	var layer_from_drawings: TileMapLayer = get_node_or_null("Drawings/" + fallback_name) as TileMapLayer

	if layer_from_drawings != null:
		return layer_from_drawings

	var layer_from_search: TileMapLayer = find_child(fallback_name, true, false) as TileMapLayer

	if layer_from_search != null:
		return layer_from_search

	return null


func get_world_bounds_from_layer(layer: TileMapLayer, padding: Vector2) -> Array[Vector2]:
	var bounds := LevelManager.get_layer_world_rect(layer)
	if not bounds.has_area():
		push_warning("Map: missing or empty TileMapLayer")
		return []
	return [bounds.position - padding, bounds.end + padding]
