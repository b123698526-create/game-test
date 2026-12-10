class_name State_stun
extends State


@export var knockback_speed: float = 90.0
@export var decelerate_speed: float = 900.0
@export var stun_duration: float = 0.18
@export var invulnerable_duration: float = 0.6

@onready var idle: State = $"../Idle"

var hit_box: Node2D = null
var next_state: State = null
var _stun_timer_running: bool = false
var _entry_generation: int = 0


func init() -> void:
	if player == null:
		return

	if player.has_signal("player_damaged"):
		if not player.player_damaged.is_connected(_player_damage):
			player.player_damaged.connect(_player_damage)


func enter() -> void:
	_entry_generation += 1
	next_state = null
	_stun_timer_running = false

	var knockback_direction: Vector2 = Vector2.ZERO

	if is_instance_valid(hit_box):
		knockback_direction = hit_box.global_position.direction_to(player.global_position)
	else:
		knockback_direction = -player.cardinal_direction

	if knockback_direction == Vector2.ZERO:
		knockback_direction = Vector2.DOWN

	player.velocity = knockback_direction.normalized() * knockback_speed

	player.set_direction()
	player.update_animation("stun")
	player.make_invulnerable(invulnerable_duration)

	if player.effect_animation_player != null:
		if player.effect_animation_player.has_animation("damaged"):
			player.effect_animation_player.play("damaged")

	_start_stun_timer()


func exit() -> void:
	_entry_generation += 1
	next_state = null
	player.velocity = Vector2.ZERO


func process(_delta: float) -> State:
	return next_state


func physics(delta: float) -> State:
	player.velocity = player.velocity.move_toward(Vector2.ZERO, decelerate_speed * delta)
	return null


func _player_damage(_hit_box: Node) -> void:
	if _hit_box is Node2D:
		hit_box = _hit_box as Node2D
	else:
		hit_box = null

	state_machine.change_state(self)


func _start_stun_timer() -> void:
	if _stun_timer_running:
		return

	_stun_timer_running = true
	_wait_for_stun_end(_entry_generation)


func _wait_for_stun_end(generation: int) -> void:
	await get_tree().create_timer(stun_duration).timeout

	if generation == _entry_generation and state_machine.current_state == self:
		next_state = idle
