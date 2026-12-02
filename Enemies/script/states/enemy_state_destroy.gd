class_name EnemyStateDestroy
extends EnemyState


@export var anim_name: StringName = &"destroy_down"
@export var destroy_duration: float = 0.6
@export var remove_from_scene: bool = false


var _timer: float = 0.0


func init() -> void:
	if enemy == null:
		return

	if not enemy.enemy_destroyed.is_connected(_on_enemy_destroyed):
		enemy.enemy_destroyed.connect(_on_enemy_destroyed)


func enter() -> void:
	print("ENTER DESTROY")

	_timer = destroy_duration

	enemy.velocity = Vector2.ZERO
	enemy.invulnerable = true
	enemy.player = null
	enemy.player_detected = false

	if enemy.has_animation_by_name(anim_name):
		enemy.play_animation_by_name(anim_name, true)
	else:
		push_warning(enemy.name + " 找不到死亡動畫：" + String(anim_name))


func exit() -> void:
	pass


func process(delta: float) -> EnemyState:
	_timer -= delta

	if _timer <= 0.0:
		if remove_from_scene:
			enemy.queue_free()
		else:
			enemy.despawn()

	return null


func physics(_delta: float) -> EnemyState:
	enemy.velocity = Vector2.ZERO
	return null


func _on_enemy_destroyed(_hit_box: HitBox) -> void:
	if state_machine == null:
		return

	if state_machine.current_state == self:
		return

	state_machine.change_state(self)
