class_name EnemyStateStun
extends EnemyState


@export var anim_name: String = "stun"
@export var stun_time: float = 0.35
@export var next_state: EnemyState


var _timer: float = 0.0


func init() -> void:
	if enemy == null:
		return

	if not enemy.enemy_damage.is_connected(_on_enemy_damaged):
		enemy.enemy_damage.connect(_on_enemy_damaged)


func enter() -> void:
	print("ENTER ENEMY STUN")

	_timer = stun_time
	enemy.velocity = Vector2.ZERO
	enemy.update_animation(anim_name)


func exit() -> void:
	print("EXIT ENEMY STUN")
	enemy.velocity = Vector2.ZERO


func process(delta: float) -> EnemyState:
	_timer -= delta

	if _timer <= 0.0:
		if next_state != null:
			return next_state

		return get_parent().get_node_or_null("wander") as EnemyState

	return null


func physics(_delta: float) -> EnemyState:
	enemy.velocity = Vector2.ZERO
	return null


func _on_enemy_damaged(_hit_box: HitBox) -> void:
	if state_machine == null:
		return

	if state_machine.current_state == self:
		return

	var destroy_state := get_parent().get_node_or_null("destroy") as EnemyState

	if state_machine.current_state == destroy_state:
		return

	state_machine.change_state(self)
