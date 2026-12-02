class_name State_attack
extends State


@export var anim_name: String = "attack"
@export var fallback_duration: float = 0.25

@onready var idle: State = $"../Idle"
@onready var walk: State = $"../Walk"

var next_state: State = null
var _waiting_fallback: bool = false


func enter() -> void:
	next_state = null
	_waiting_fallback = false

	player.velocity = Vector2.ZERO

	# 先鎖定滑鼠方向
	player.lock_attack_direction_to_mouse()

	# 讓角色動畫方向也跟著滑鼠方向
	player.set_direction(player.attack_direction)

	# 開啟攻擊盒
	player.set_attack_hit_box_enabled(true)

	if player.animation_player != null:
		if not player.animation_player.animation_finished.is_connected(_on_animation_finished):
			player.animation_player.animation_finished.connect(_on_animation_finished)

		var direction_anim_name: String = anim_name + "_" + str(player.anim_direction())

		if player.animation_player.has_animation(direction_anim_name):
			player.animation_player.play(direction_anim_name)
		elif player.animation_player.has_animation(anim_name):
			player.animation_player.play(anim_name)
		else:
			_start_fallback_timer()
	else:
		_start_fallback_timer()


func exit() -> void:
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


func handle_input(_event: InputEvent) -> State:
	return null


func _on_animation_finished(_anim_name: StringName) -> void:
	_go_next_state()


func _start_fallback_timer() -> void:
	if _waiting_fallback:
		return

	_waiting_fallback = true
	_fallback_finish()


func _fallback_finish() -> void:
	await get_tree().create_timer(fallback_duration).timeout

	if state_machine.current_state == self:
		_go_next_state()


func _go_next_state() -> void:
	if player.direction != Vector2.ZERO:
		next_state = walk
	else:
		next_state = idle
