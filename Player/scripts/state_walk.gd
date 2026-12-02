class_name State_walk
extends State


@onready var idle: State = $"../Idle"
@onready var attack: State = $"../Attack"


func enter() -> void:
	player.update_animation("walk")


func process(_delta: float) -> State:
	if player.wants_attack():
		return attack

	if player.direction == Vector2.ZERO:
		return idle

	player.set_direction(player.direction)
	player.update_animation("walk")

	return null


func physics(_delta: float) -> State:
	player.velocity = player.direction * player.move_speed
	return null


func handle_input(_event: InputEvent) -> State:
	return null
