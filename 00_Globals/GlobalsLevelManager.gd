extends Node


signal TileMapBoundsChanged(bounds)
signal PlayerBoundsChanged(bounds)


var current_tilemap_bounds: Array[Vector2] = []
var current_player_bounds: Array[Vector2] = []


func ChangeMapBounds(camera_bounds: Array[Vector2], player_bounds: Array[Vector2]) -> void:
	# 兩組邊界都有效才更新，避免相機與玩家資料不同步。
	if not _valid_bounds(camera_bounds) or not _valid_bounds(player_bounds):
		push_warning("LevelManager: invalid map bounds")
		return

	current_tilemap_bounds = camera_bounds.duplicate()
	current_player_bounds = player_bounds.duplicate()

	TileMapBoundsChanged.emit(current_tilemap_bounds)
	PlayerBoundsChanged.emit(current_player_bounds)


func get_camera_bounds() -> Array[Vector2]:
	return current_tilemap_bounds


func get_player_bounds() -> Array[Vector2]:
	return current_player_bounds


func _valid_bounds(bounds: Array[Vector2]) -> bool:
	return (bounds.size() == 2 and bounds[0].is_finite() and bounds[1].is_finite()
		and bounds[1].x > bounds[0].x and bounds[1].y > bounds[0].y)


func get_layer_world_rect(layer: TileMapLayer) -> Rect2:
	if layer == null or layer.tile_set == null:
		return Rect2()
	var used := layer.get_used_rect()
	if used.size.x <= 0 or used.size.y <= 0:
		return Rect2()

	# 轉換四個角點，避免旋轉或負縮放造成邊界反轉。
	var tile_size := Vector2(layer.tile_set.tile_size)
	var first := Vector2(used.position) * tile_size
	var last := Vector2(used.end) * tile_size
	var rect := Rect2(layer.to_global(first), Vector2.ZERO)
	rect = rect.expand(layer.to_global(Vector2(last.x, first.y)))
	rect = rect.expand(layer.to_global(Vector2(first.x, last.y)))
	return rect.expand(layer.to_global(last))
