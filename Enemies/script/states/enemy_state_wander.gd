class_name EnemyStateWander
extends EnemyState


@export var anim_name: String = "wander"
@export var wander_speed: float = 30.0
@export var wander_time_min: float = 1.0
@export var wander_time_max: float = 2.0


var _direction: Vector2 = Vector2.ZERO
var _timer: float = 0.0


func enter() -> void:
	print("ENTER WANDER")
	pick_new_direction()


func exit() -> void:
	print("EXIT WANDER")
	enemy.velocity = Vector2.ZERO


func process(delta: float) -> EnemyState:
	if enemy.player_detected and is_instance_valid(enemy.player):
		var chase_state := get_node_or_null("../chase") as EnemyState
		if chase_state != null:
			return chase_state

	_timer -= delta

	if _timer <= 0.0:
		pick_new_direction()

	return null


func physics(_delta: float) -> EnemyState:
	enemy.velocity = _direction * wander_speed
	enemy.set_direction(_direction)
	enemy.update_animation(anim_name)
	enemy.move_and_slide()

	return null


func pick_new_direction() -> void:
	var rand_index: int = randi_range(0, enemy.DIR_4.size() - 1)

	_direction = enemy.DIR_4[rand_index]
	_timer = randf_range(wander_time_min, wander_time_max)

	print("SLIME WANDER DIR: ", _direction)

	enemy.set_direction(_direction)
	enemy.update_animation(anim_name)
