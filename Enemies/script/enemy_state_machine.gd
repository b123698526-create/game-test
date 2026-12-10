class_name EnemyStateMachine
extends Node


var states: Array[EnemyState] = []
var prev_state: EnemyState = null
var current_state: EnemyState = null


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_DISABLED


func _process(delta: float) -> void:
	if current_state == null:
		return

	if current_state.enemy == null:
		return

	change_state(current_state.process(delta))


func _physics_process(delta: float) -> void:
	if current_state == null:
		return

	if current_state.enemy == null:
		return

	change_state(current_state.physics(delta))


func initialize(_enemy: Enemy) -> void:
	if current_state != null:
		current_state.exit()
	current_state = null
	prev_state = null
	process_mode = Node.PROCESS_MODE_DISABLED
	states.clear()

	for child in get_children():
		if child is EnemyState:
			states.append(child)

	for state in states:
		state.enemy = _enemy
		state.state_machine = self
		state.init()

	if _enemy.animation_player != null:
		var callable_player := Callable(self, "_on_animation_player_finished")

		if not _enemy.animation_player.animation_finished.is_connected(callable_player):
			_enemy.animation_player.animation_finished.connect(callable_player)

	if _enemy.animated_sprite != null:
		var callable_sprite := Callable(self, "_on_animated_sprite_finished")

		if not _enemy.animated_sprite.animation_finished.is_connected(callable_sprite):
			_enemy.animated_sprite.animation_finished.connect(callable_sprite)

	if states.size() > 0:
		change_state(states[0])
		process_mode = Node.PROCESS_MODE_INHERIT


func change_state(new_state: EnemyState) -> void:
	if new_state == null:
		return

	if new_state == current_state:
		return

	var current_state_name: String = "null"

	if current_state != null:
		current_state_name = String(current_state.name)

	print("CHANGE STATE: ", current_state_name, " -> ", String(new_state.name))

	if current_state != null:
		current_state.exit()

	prev_state = current_state
	current_state = new_state
	current_state.enter()


func _on_animation_player_finished(anim_name: StringName) -> void:
	if current_state != null:
		current_state.animation_finished(anim_name)


func _on_animated_sprite_finished() -> void:
	if current_state == null:
		return

	if current_state.enemy == null:
		return

	if current_state.enemy.animated_sprite == null:
		return

	current_state.animation_finished(current_state.enemy.animated_sprite.animation)
