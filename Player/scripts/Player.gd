class_name Player
extends CharacterBody2D


signal direction_changed(new_direction: Vector2)
signal player_damaged(hit_box: Node)


@export var move_speed: float = 120.0
@export var hp: int = 3

@onready var sprite: Sprite2D = get_node_or_null("Sprite2D") as Sprite2D
@onready var state_machine: PlayerStateMachine = get_node_or_null("StateMachine") as PlayerStateMachine
@onready var hurt_box: Area2D = get_node_or_null("HurtBox") as Area2D
@onready var animation_player: AnimationPlayer = get_node_or_null("AnimationPlayer") as AnimationPlayer
@onready var effect_animation_player: AnimationPlayer = get_node_or_null("EffectAnimationPlayer") as AnimationPlayer

var direction: Vector2 = Vector2.ZERO
var cardinal_direction: Vector2 = Vector2.DOWN
var attack_direction: Vector2 = Vector2.RIGHT

var attack_pivot: Node2D = null
var attack_hit_box: Area2D = null
var attack_collision_shape: CollisionShape2D = null

var _max_hp: int = 0
var invulnerable: bool = false
var _invulnerability_generation: int = 0
var _attack_direction_locked: bool = false


func _ready() -> void:
	_max_hp = maxi(hp, 0)
	PlayerHur.update_hp(hp, _max_hp)
	_setup_attack_nodes()
	set_attack_hit_box_enabled(false)

	if state_machine != null:
		state_machine.initialize(self)
	else:
		push_warning("Player 找不到 StateMachine")

	if hurt_box != null and hurt_box.has_signal("damaged"):
		if not hurt_box.is_connected("damaged", Callable(self, "_take_damage")):
			hurt_box.connect("damaged", Callable(self, "_take_damage"))


func _process(_delta: float) -> void:
	direction = _read_movement_input()


func _physics_process(_delta: float) -> void:
	if not _attack_direction_locked:
		update_attack_direction_to_mouse()
	move_and_slide()


func _setup_attack_nodes() -> void:
	var pivot_node: Node = get_node_or_null("AttackPivot")

	if pivot_node is Node2D:
		attack_pivot = pivot_node as Node2D
	elif pivot_node != null:
		push_warning("AttackPivot 存在，但類型不是 Node2D。請把 AttackPivot 的類型改成 Node2D")
	else:
		attack_pivot = Node2D.new()
		attack_pivot.name = "AttackPivot"
		add_child(attack_pivot)
		push_warning("Player 沒有 AttackPivot，已在執行時建立。建議你在場景中手動建立 AttackPivot(Node2D)")

	if attack_pivot != null:
		attack_hit_box = attack_pivot.get_node_or_null("HitBox") as Area2D

	if attack_hit_box == null:
		attack_hit_box = get_node_or_null("HitBox") as Area2D

	if attack_hit_box != null and attack_pivot != null and attack_hit_box.get_parent() != attack_pivot:
		attack_hit_box.reparent(attack_pivot, true)

	if attack_hit_box != null:
		attack_collision_shape = attack_hit_box.get_node_or_null("CollisionShape2D") as CollisionShape2D
		if attack_collision_shape == null:
			for child in attack_hit_box.get_children():
				if child is CollisionShape2D:
					attack_collision_shape = child as CollisionShape2D
					break
	else:
		push_warning("Player 找不到 HitBox。請確認 HitBox 在 Player/AttackPivot/HitBox")


func _read_movement_input() -> Vector2:
	var input_vector := Vector2.ZERO

	input_vector.x = _action_strength_safe("right") - _action_strength_safe("left")
	input_vector.y = _action_strength_safe("down") - _action_strength_safe("up")

	return input_vector.normalized()


func _action_strength_safe(action_name: StringName) -> float:
	if not InputMap.has_action(action_name):
		return 0.0

	return Input.get_action_strength(action_name)


func wants_attack() -> bool:
	if not InputMap.has_action("attack"):
		return false

	return Input.is_action_just_pressed("attack")


func update_attack_direction_to_mouse() -> void:
	if attack_pivot == null:
		return

	var direction_to_mouse: Vector2 = get_global_mouse_position() - global_position

	if direction_to_mouse.length() < 1.0:
		return

	var raw_direction: Vector2 = direction_to_mouse.normalized()

	if abs(raw_direction.x) > abs(raw_direction.y):
		if raw_direction.x > 0:
			attack_direction = Vector2.RIGHT
		else:
			attack_direction = Vector2.LEFT
	else:
		if raw_direction.y > 0:
			attack_direction = Vector2.DOWN
		else:
			attack_direction = Vector2.UP

	attack_pivot.rotation = attack_direction.angle()+ deg_to_rad(90)


func lock_attack_direction_to_mouse() -> void:
	update_attack_direction_to_mouse()
	_attack_direction_locked = true


func unlock_attack_direction() -> void:
	_attack_direction_locked = false


func set_attack_hit_box_enabled(enabled: bool) -> void:
	if attack_hit_box != null:
		# 受傷盒偵測的是 monitorable，不能只切換 monitoring。
		attack_hit_box.set_deferred("monitorable", enabled)
		attack_hit_box.set_deferred("monitoring", enabled)

	if attack_collision_shape != null:
		attack_collision_shape.set_deferred("disabled", not enabled)


func set_direction(new_direction: Vector2 = Vector2.ZERO) -> bool:
	if new_direction == Vector2.ZERO:
		new_direction = direction

	if new_direction == Vector2.ZERO:
		return false

	var new_cardinal_direction: Vector2 = cardinal_direction

	if abs(new_direction.x) > abs(new_direction.y):
		if new_direction.x > 0:
			new_cardinal_direction = Vector2.RIGHT
		else:
			new_cardinal_direction = Vector2.LEFT
	else:
		if new_direction.y > 0:
			new_cardinal_direction = Vector2.DOWN
		else:
			new_cardinal_direction = Vector2.UP

	if new_cardinal_direction == cardinal_direction:
		return false

	cardinal_direction = new_cardinal_direction
	direction_changed.emit(cardinal_direction)

	if sprite != null:
		if cardinal_direction == Vector2.LEFT:
			sprite.scale.x = -abs(sprite.scale.x)
		elif cardinal_direction == Vector2.RIGHT:
			sprite.scale.x = abs(sprite.scale.x)

	return true


func update_animation(state_name: String) -> void:
	if animation_player == null:
		return

	var animation_name := state_name + "_" + anim_direction()

	if animation_player.has_animation(animation_name):
		animation_player.play(animation_name)
	elif animation_player.has_animation(state_name):
		animation_player.play(state_name)


func anim_direction() -> String:
	match cardinal_direction:
		Vector2.UP:
			return "up"
		Vector2.DOWN:
			return "down"
		Vector2.LEFT:
			return "side"
		Vector2.RIGHT:
			return "side"
		_:
			return "down"


func _take_damage(hit_box: Node) -> void:
	if invulnerable:
		return

	player_damaged.emit(hit_box)
	update_hp(-1)


func update_hp(value: int) -> void:
	hp += value

	if hp <= 0:
		hp = 0
	PlayerHur.update_hp(hp, _max_hp)


func make_invulnerable(duration: float = 1.0) -> void:
	_invulnerability_generation += 1
	var generation := _invulnerability_generation
	invulnerable = true

	if hurt_box != null:
		hurt_box.set_deferred("monitoring", false)

	await get_tree().create_timer(maxf(duration, 0.0)).timeout
	# 舊計時器不得提前解除新的一次無敵。
	if generation != _invulnerability_generation:
		return

	invulnerable = false

	if hurt_box != null:
		hurt_box.set_deferred("monitoring", true)
