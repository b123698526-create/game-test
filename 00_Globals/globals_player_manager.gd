extends Node


signal player_spawned(player_node: Node2D)


const PLAYER_SCENE_PATH: String = "res://Player/spripes/Warrior.tscn"

var player: Node2D = null


func _ready() -> void:
	call_deferred("_cache_existing_player")


func _cache_existing_player() -> void:
	var existing_player := get_tree().get_first_node_in_group("Player") as Node2D

	if existing_player != null:
		player = existing_player


func get_player() -> Node2D:
	if player != null and is_instance_valid(player):
		return player

	player = get_tree().get_first_node_in_group("Player") as Node2D

	return player


func ensure_player() -> Node2D:
	var existing_player := get_player()

	if existing_player != null:
		return existing_player

	var player_scene := load(PLAYER_SCENE_PATH) as PackedScene

	if player_scene == null:
		push_warning("PlayerManager 找不到玩家場景：" + PLAYER_SCENE_PATH)
		return null

	var new_player := player_scene.instantiate() as Node2D

	if new_player == null:
		push_warning("PlayerManager 產生玩家失敗，玩家場景根節點不是 Node2D")
		return null

	new_player.add_to_group("Player")

	player = new_player

	return player


func set_as_parent(new_parent: Node) -> void:
	if new_parent == null:
		push_warning("PlayerManager.set_as_parent() 收到 null")
		return

	var target_player := ensure_player()

	if target_player == null:
		return

	var old_parent := target_player.get_parent()

	if old_parent == new_parent:
		player_spawned.emit(target_player)
		return

	if old_parent != null:
		old_parent.remove_child(target_player)

	new_parent.add_child(target_player)

	player = target_player
	player_spawned.emit(player)


func set_player_position(new_position: Vector2) -> void:
	var target_player := ensure_player()

	if target_player == null:
		return

	target_player.global_position = new_position


func get_player_position() -> Vector2:
	var target_player := get_player()

	if target_player == null:
		return Vector2.ZERO

	return target_player.global_position
