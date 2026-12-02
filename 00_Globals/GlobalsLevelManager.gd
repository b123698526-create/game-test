extends Node


signal TileMapBoundsChanged(bounds)
signal PlayerBoundsChanged(bounds)


var current_tilemap_bounds: Array[Vector2] = []
var current_player_bounds: Array[Vector2] = []


func _ready() -> void:
	pass


func ChangeMapBounds(camera_bounds: Array[Vector2], player_bounds: Array[Vector2]) -> void:
	current_tilemap_bounds = camera_bounds
	current_player_bounds = player_bounds

	TileMapBoundsChanged.emit(current_tilemap_bounds)
	PlayerBoundsChanged.emit(current_player_bounds)


func get_camera_bounds() -> Array[Vector2]:
	return current_tilemap_bounds


func get_player_bounds() -> Array[Vector2]:
	return current_player_bounds
