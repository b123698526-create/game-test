class_name PlayerCamera
extends Camera2D


func _ready() -> void:
	if not LevelManager.TileMapBoundsChanged.is_connected(UpdateLimits):
		LevelManager.TileMapBoundsChanged.connect(UpdateLimits)

	UpdateLimits(LevelManager.current_tilemap_bounds)


func UpdateLimits(bounds: Array[Vector2]) -> void:
	if bounds.is_empty():
		return

	if bounds.size() < 2:
		return

	limit_left = int(bounds[0].x)
	limit_top = int(bounds[0].y)
	limit_right = int(bounds[1].x)
	limit_bottom = int(bounds[1].y)
