class_name LevelMap
extends Node2D

@export var is_start_map: bool = false
@export var map_id: String = ""

@export var camera_bounds_layer_path: NodePath = ^"Drawings/Wall"
@export var player_bounds_layer_path: NodePath = ^"Drawings/Floor"
@export var player_spawn_path: NodePath = ^"PlayerSpawn"

@export var camera_bounds_padding: Vector2 = Vector2.ZERO
@export var player_padding: float = 48.0



signal TileMapBoundsChanged(bounds: Rect2)

var current_tilemap_bounds: Rect2 = Rect2()
var current_player_bounds: Rect2 = Rect2()


func ChangeTilemapBounds(bounds: Rect2) -> void:
	current_tilemap_bounds = bounds
	TileMapBoundsChanged.emit(bounds)

func get_map_label() -> String:
	if map_id.is_empty():
		return name

	return map_id


func activate_map() -> void:
	show()
	process_mode = Node.PROCESS_MODE_INHERIT

	var camera_bounds := get_camera_bounds()
	var player_bounds := get_player_bounds()

	if not camera_bounds.has_area() or not player_bounds.has_area():
		push_warning("LevelMap: invalid map bounds")
		return

	var camera_points: Array[Vector2] = [
		camera_bounds.position,
		camera_bounds.end
	]
	var player_points: Array[Vector2] = [
		player_bounds.position,
		player_bounds.end
	]
	LevelManager.ChangeMapBounds(camera_points, player_points)


func deactivate_map() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_DISABLED


func get_player_spawn_position() -> Vector2:
	var spawn := get_node_or_null(player_spawn_path) as Node2D
	# 舊版 Area01 將出生點設為 TileMapLayer 的同層節點。
	var map_node: Node2D = self
	if spawn == null and map_node is TileMapLayer and get_parent() != null:
		spawn = get_parent().get_node_or_null(player_spawn_path) as Node2D

	if spawn == null:
		return global_position

	return spawn.global_position


func get_camera_bounds() -> Rect2:
	var layer := get_node_or_null(camera_bounds_layer_path) as TileMapLayer
	var map_node: Node2D = self
	if layer == null and map_node is TileMapLayer:
		layer = map_node as TileMapLayer

	if layer == null:
		push_warning("找不到相機邊界圖層：" + str(camera_bounds_layer_path))
		return Rect2(global_position, Vector2.ZERO)

	var bounds := _get_layer_global_bounds(layer)
	if not bounds.has_area():
		return bounds
	return bounds.grow_individual(
		camera_bounds_padding.x,
		camera_bounds_padding.y,
		camera_bounds_padding.x,
		camera_bounds_padding.y
	)


func get_player_bounds() -> Rect2:
	var layer := get_node_or_null(player_bounds_layer_path) as TileMapLayer
	var map_node: Node2D = self
	if layer == null and map_node is TileMapLayer:
		layer = map_node as TileMapLayer

	if layer == null:
		push_warning("找不到玩家邊界圖層：" + str(player_bounds_layer_path))
		return Rect2(global_position, Vector2.ZERO)

	var bounds := _get_layer_global_bounds(layer)
	if not bounds.has_area():
		return bounds
	return bounds.grow(-player_padding)


func _get_layer_global_bounds(layer: TileMapLayer) -> Rect2:
	return LevelManager.get_layer_world_rect(layer)
