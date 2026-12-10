class_name EnemyStateAttack
extends EnemyState


@export var anim_name: StringName = &"attack_down"
@export var attack_duration: float = 0.65
@export var attack_cooldown: float = 1.1

@export var hitbox_enable_time: float = 0.15
@export var hitbox_disable_time: float = 0.30

@export var next_state: EnemyState


@onready var hit_box: Area2D = $"../../HitBox"
@onready var hit_box_shape: CollisionShape2D = $"../../HitBox/CollisionShape2D"


var _attack_timer: float = 0.0
var _hitbox_enabled: bool = false
var _hitbox_disabled: bool = false
var _animation_finished: bool = false
var _can_exit: bool = false
var _finish_started: bool = false
var _entry_generation: int = 0


func init() -> void:
	disable_hit_box()


func enter() -> void:
	_entry_generation += 1
	print("ENTER ATTACK")

	_attack_timer = 0.0
	_hitbox_enabled = false
	_hitbox_disabled = false
	_animation_finished = false
	_can_exit = false
	_finish_started = false

	enemy.velocity = Vector2.ZERO

	if enemy.has_animation_by_name(anim_name):
		enemy.play_animation_by_name(anim_name, true)
	else:
		push_warning(name + " 找不到攻擊動畫：" + String(anim_name))
		_finish_attack()

	disable_hit_box()


func exit() -> void:
	_entry_generation += 1
	print("EXIT ATTACK")
	disable_hit_box()


func process(delta: float) -> EnemyState:
	_attack_timer += delta

	if not _animation_finished and not _hitbox_enabled and _attack_timer >= hitbox_enable_time:
		_hitbox_enabled = true
		enable_hit_box()

	if not _hitbox_disabled and _attack_timer >= hitbox_disable_time:
		_hitbox_disabled = true
		disable_hit_box()

	if not _animation_finished and _attack_timer >= attack_duration:
		_finish_attack()

	if _animation_finished and _can_exit:
		return get_next_state()

	return null


func physics(_delta: float) -> EnemyState:
	enemy.velocity = Vector2.ZERO
	return null


func enable_hit_box() -> void:
	print("ENABLE ENEMY HITBOX")

	if hit_box != null:
		hit_box.set_deferred("monitoring", true)

	if hit_box_shape != null:
		hit_box_shape.set_deferred("disabled", false)


func disable_hit_box() -> void:
	print("DISABLE ENEMY HITBOX")

	if hit_box != null:
		hit_box.set_deferred("monitoring", false)

	if hit_box_shape != null:
		hit_box_shape.set_deferred("disabled", true)


func animation_finished(_anim_name: StringName) -> void:
	if _anim_name != anim_name:
		return

	_finish_attack()


func _finish_attack() -> void:
	if _finish_started:
		return

	_finish_started = true
	_animation_finished = true
	disable_hit_box()

	var generation := _entry_generation
	await get_tree().create_timer(attack_cooldown).timeout

	if generation == _entry_generation and state_machine.current_state == self:
		_can_exit = true


func get_next_state() -> EnemyState:
	if next_state != null:
		return next_state

	var parent := get_parent()

	if parent == null:
		return null

	return parent.get_node_or_null("chase") as EnemyState
