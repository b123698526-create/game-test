class_name PlayerCamera
extends Camera2D


func _ready() -> void:
	if not LevelManager.TileMapBoundsChanged.is_connected(UpdateLimits):
		LevelManager.TileMapBoundsChanged.connect(UpdateLimits)

	UpdateLimits(LevelManager.current_tilemap_bounds)


func UpdateLimits(bounds: Array[Vector2]) -> void:
	if bounds.size() != 2:
		return
	if not bounds[0].is_finite() or not bounds[1].is_finite():
		return
	if bounds[1].x <= bounds[0].x or bounds[1].y <= bounds[0].y:
		return

	limit_left = int(bounds[0].x)
	limit_top = int(bounds[0].y)
	limit_right = int(bounds[1].x)
	limit_bottom = int(bounds[1].y)
