extends Area2D


var _is_transitioning: bool = false


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if _is_transitioning:
		return

	if not body.is_in_group("Player"):
		return

	_is_transitioning = true
	call_deferred("_transition_to_random_map")


func _transition_to_random_map() -> void:
	var level := get_tree().get_first_node_in_group("level_controller")

	if level == null:
		push_warning("找不到 level_controller，請確認 Playground 的 level.gd 有 add_to_group")
		_is_transitioning = false
		return

	if not level.has_method("transition_to_random_map"):
		push_warning("level_controller 沒有 transition_to_random_map 方法")
		_is_transitioning = false
		return

	level.transition_to_random_map()

	await get_tree().create_timer(0.2).timeout
	_is_transitioning = false
