class_name EnemyStateIdle
extends EnemyState


@export var anim_name: String = "idle"
@export var chase_state: EnemyState
@export var next_state: EnemyState


func enter() -> void:
	print("ENTER IDLE")

	enemy.velocity = Vector2.ZERO
	enemy.update_animation(anim_name)


func exit() -> void:
	print("EXIT IDLE")


func process(_delta: float) -> EnemyState:
	if enemy.player_detected and enemy.player != null:
		var target_chase_state := get_chase_state()

		if target_chase_state == null:
			print("IDLE 找不到 chase 狀態")
			return null

		print("IDLE CHANGE TO CHASE")
		return target_chase_state

	return null


func physics(_delta: float) -> EnemyState:
	return null


func get_chase_state() -> EnemyState:
	if chase_state != null:
		return chase_state

	var parent := get_parent()

	if parent == null:
		return null

	return parent.get_node_or_null("chase") as EnemyState
