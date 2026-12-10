class_name interactionsHost
extends Node2D


@onready var player: Node = get_parent()


func _ready() -> void:
	if player == null:
		push_warning("InteractionsHost 找不到父節點")
		return

	if not player.has_signal("direction_changed"):
		push_warning("玩家節點沒有 direction_changed 訊號")
		return

	if not player.is_connected("direction_changed", Callable(self, "update_direction")):
		player.connect("direction_changed", Callable(self, "update_direction"))


func update_direction(new_direction: Vector2) -> void:
	match new_direction:
		Vector2.DOWN:
			rotation_degrees = 0
		Vector2.UP:
			rotation_degrees = 180
		Vector2.RIGHT:
			rotation_degrees = -90
		Vector2.LEFT:
			rotation_degrees = 90
		_:
			rotation_degrees = 0
