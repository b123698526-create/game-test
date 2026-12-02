class_name EnemyStateChase
extends EnemyState


@export var anim_name: String = "wander"

@export var chase_speed: float = 150.0
@export var burst_speed: float = 230.0
@export var burst_time: float = 0.25

@export var acceleration: float = 1200.0
@export var deceleration: float = 900.0

@export var attack_distance: float = 42.0
@export var min_chase_time_before_attack: float = 0.25

@export var attack_state: EnemyState
@export var next_state: EnemyState

var _chase_time: float = 0.0


func enter() -> void:
	print("ENTER CHASE")

	_chase_time = 0.0
	enemy.update_animation(anim_name)


func exit() -> void:
	enemy.velocity = Vector2.ZERO


func process(_delta: float) -> EnemyState:
	if enemy.player == null or enemy.player_detected == false:
		print("CHASE LOST PLAYER")
		return next_state

	var distance_to_player := enemy.global_position.distance_to(enemy.player.global_position)

	# 追擊至少跑一小段時間，避免一看到玩家就原地 attack
	if _chase_time >= min_chase_time_before_attack:
		if attack_state != null and distance_to_player <= attack_distance:
			print("CHANGE TO ATTACK")
			enemy.velocity = Vector2.ZERO
			return attack_state

	return null


func physics(delta: float) -> EnemyState:
	if enemy.player == null or enemy.player_detected == false:
		return next_state

	_chase_time += delta

	var to_player := enemy.player.global_position - enemy.global_position

	if to_player == Vector2.ZERO:
		return null

	var direction_to_player := to_player.normalized()

	var current_speed := chase_speed

	# 剛進入 chase 的前幾秒給一段爆衝
	if _chase_time <= burst_time:
		current_speed = burst_speed

	var target_velocity := direction_to_player * current_speed

	enemy.velocity = enemy.velocity.move_toward(target_velocity, acceleration * delta)

	enemy.set_direction(direction_to_player)
	enemy.update_animation(anim_name)
	enemy.move_and_slide()

	return null
