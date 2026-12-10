class_name PlayerStateMachine
extends Node


var states: Array[State] = []
var prev_state: State
var current_state: State


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_DISABLED


func _process(delta: float) -> void:
	if current_state == null:
		return

	change_state(current_state.process(delta))


func _physics_process(delta: float) -> void:
	if current_state == null:
		return

	change_state(current_state.physics(delta))


func _unhandled_input(event: InputEvent) -> void:
	if current_state == null:
		return

	change_state(current_state.handle_input(event))


func initialize(_player: Player) -> void:
	if current_state != null:
		current_state.exit()
	current_state = null
	prev_state = null
	process_mode = Node.PROCESS_MODE_DISABLED
	states.clear()

	for child in get_children():
		if child is State:
			states.append(child)

	if states.size() == 0:
		push_warning("PlayerStateMachine 沒有任何 State 子節點")
		return

	for state in states:
		state.player = _player
		state.state_machine = self
		state.init()

	change_state(states[0])
	process_mode = Node.PROCESS_MODE_INHERIT


func change_state(new_state: State) -> void:
	if new_state == null or new_state == current_state:
		return

	if current_state != null:
		current_state.exit()

	prev_state = current_state
	current_state = new_state
	current_state.enter()
