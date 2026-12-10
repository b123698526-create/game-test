class_name State_attack
extends State


@export var anim_name: String = "attack"
@export var fallback_duration: float = 0.25

@onready var idle: State = $"../Idle"
@onready var walk: State = $"../Walk"

var next_state: State = null
var _waiting_fallback: bool = false
var _entry_generation: int = 0
var _expected_animation: StringName = &""


func enter() -> void:
	_entry_generation += 1
	next_state = null
	_waiting_fallback = false
	_expected_animation = &""

	player.velocity = Vector2.ZERO

	# 攻擊期間固定方向，讓動畫與命中盒一致。
	player.lock_attack_direction_to_mouse()

	player.set_direction(player.attack_direction)

	player.set_attack_hit_box_enabled(true)

	if player.animation_player != null:
		if not player.animation_player.animation_finished.is_connected(_on_animation_finished):
			player.animation_player.animation_finished.connect(_on_animation_finished)

		var direction_anim_name: String = anim_name + "_" + str(player.anim_direction())

		if player.animation_player.has_animation(direction_anim_name):
			_expected_animation = StringName(direction_anim_name)
			player.animation_player.play(direction_anim_name)
		elif player.animation_player.has_animation(anim_name):
			_expected_animation = StringName(anim_name)
			player.animation_player.play(anim_name)
		else:
			_start_fallback_timer()
	else:
		_start_fallback_timer()


func exit() -> void:
	_entry_generation += 1
	player.unlock_attack_direction()
	player.set_attack_hit_box_enabled(false)
	next_state = null

	if player.animation_player != null:
		if player.animation_player.animation_finished.is_connected(_on_animation_finished):
			player.animation_player.animation_finished.disconnect(_on_animation_finished)


func process(_delta: float) -> State:
	return next_state


func physics(_delta: float) -> State:
	player.velocity = Vector2.ZERO
	return null


func _on_animation_finished(finished_animation: StringName) -> void:
	if finished_animation == _expected_animation:
		_go_next_state()


func _start_fallback_timer() -> void:
	if _waiting_fallback:
		return

	_waiting_fallback = true
	_fallback_finish(_entry_generation)


func _fallback_finish(generation: int) -> void:
	await get_tree().create_timer(fallback_duration).timeout

	if generation == _entry_generation and state_machine.current_state == self:
		_go_next_state()


func _go_next_state() -> void:
	if player.direction != Vector2.ZERO:
		next_state = walk
	else:
		next_state = idle
