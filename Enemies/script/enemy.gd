class_name Enemy
extends CharacterBody2D


signal direction_changed(_new_direction: Vector2)
signal enemy_damage(hit_box: HitBox)
signal enemy_destroyed(hit_box: HitBox)


const DIR_4: Array[Vector2] = [
	Vector2.RIGHT,
	Vector2.DOWN,
	Vector2.LEFT,
	Vector2.UP
]


@export var hp: int = 3
@export var invulnerable: bool = false
@export var side_sprite_faces_left: bool = false



@onready var sprite: Sprite2D = get_node_or_null("Sprite2D") as Sprite2D
@onready var animated_sprite: AnimatedSprite2D = get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
@onready var animation_player: AnimationPlayer = get_node_or_null("AnimationPlayer") as AnimationPlayer

@onready var hurt_box: HurtBox = get_node_or_null("HurtBox") as HurtBox
@onready var state_machine: EnemyStateMachine = get_node_or_null("EnemyStateMachine") as EnemyStateMachine
@onready var hit_box: HitBox = get_node_or_null("HitBox") as HitBox
@onready var detection_range: Area2D = get_node_or_null("DetectionRange") as Area2D


var player: Node2D = null
var player_detected: bool = false

var cardinal_direction: Vector2 = Vector2.DOWN
var direction: Vector2 = Vector2.ZERO

var spawn_position: Vector2
var max_hp: int


func _ready() -> void:
	if not is_in_group("Enemy"):
		add_to_group("Enemy")

	spawn_position = global_position
	max_hp = hp

	if detection_range != null:
		if not detection_range.body_entered.is_connected(_on_detection_range_body_entered):
			detection_range.body_entered.connect(_on_detection_range_body_entered)

		if not detection_range.body_exited.is_connected(_on_detection_range_body_exited):
			detection_range.body_exited.connect(_on_detection_range_body_exited)

	if hurt_box != null:
		if not hurt_box.damaged.is_connected(_take_damage):
			hurt_box.damaged.connect(_take_damage)

	if state_machine != null:
		state_machine.initialize(self)


func _process(_delta: float) -> void:
	pass


func _physics_process(_delta: float) -> void:
	# 移動交給 EnemyState 控制
	pass


func set_direction(_direction: Vector2) -> bool:
	if _direction == Vector2.ZERO:
		return false

	direction = _direction

	var direction_id: int = int(
		round(
			(direction + cardinal_direction * 0.1).angle() / TAU * DIR_4.size()
		)
	)

	direction_id = wrapi(direction_id, 0, DIR_4.size())

	var new_dir: Vector2 = DIR_4[direction_id]

	if new_dir == cardinal_direction:
		return false

	cardinal_direction = new_dir
	direction_changed.emit(new_dir)

	if sprite != null:
		if cardinal_direction == Vector2.LEFT:
			sprite.scale.x = 1 if side_sprite_faces_left else -1
		elif cardinal_direction == Vector2.RIGHT:
			sprite.scale.x = -1 if side_sprite_faces_left else 1
		else:
			sprite.scale.x = 1

	if animated_sprite != null:
		if cardinal_direction == Vector2.LEFT:
			animated_sprite.flip_h = false if side_sprite_faces_left else true
		elif cardinal_direction == Vector2.RIGHT:
			animated_sprite.flip_h = true if side_sprite_faces_left else false
		else:
			animated_sprite.flip_h = false

	return true
func update_animation(state: String) -> void:
	var directional_anim: String = state + "_" + anim_direction()

	if animation_player != null:
		if animation_player.has_animation(directional_anim):
			if animation_player.current_animation != directional_anim:
				animation_player.play(directional_anim)
			return

		if animation_player.has_animation(state):
			if animation_player.current_animation != state:
				animation_player.play(state)
			return

	if animated_sprite != null:
		var frames: SpriteFrames = animated_sprite.sprite_frames

		if frames != null and frames.has_animation(directional_anim):
			if animated_sprite.animation != directional_anim:
				animated_sprite.play(directional_anim)
			return

		if frames != null and frames.has_animation(state):
			if animated_sprite.animation != state:
				animated_sprite.play(state)
			return

	push_warning(name + " 找不到動畫：" + directional_anim + " 或 " + state)


func play_animation_by_name(anim_name: StringName, force_restart: bool = true) -> void:
	if animation_player != null:
		if animation_player.has_animation(anim_name):
			if force_restart:
				animation_player.stop()
				animation_player.play(anim_name)
			elif animation_player.current_animation != anim_name:
				animation_player.play(anim_name)
			return

	if animated_sprite != null:
		var frames: SpriteFrames = animated_sprite.sprite_frames

		if frames != null and frames.has_animation(anim_name):
			if force_restart:
				animated_sprite.stop()
				animated_sprite.animation = anim_name
				animated_sprite.frame = 0
				animated_sprite.play()
			elif animated_sprite.animation != anim_name:
				animated_sprite.play(anim_name)
			return

	push_warning(name + " 找不到動畫：" + String(anim_name))


func has_animation_by_name(anim_name: StringName) -> bool:
	if animation_player != null and animation_player.has_animation(anim_name):
		return true

	if animated_sprite != null:
		var frames: SpriteFrames = animated_sprite.sprite_frames

		if frames != null and frames.has_animation(anim_name):
			return true

	return false


func anim_direction() -> String:
	if cardinal_direction == Vector2.DOWN:
		return "down"

	if cardinal_direction == Vector2.UP:
		return "up"

	return "side"


func _take_damage(_hit_box: HitBox) -> void:
	print("ENEMY _take_damage RECEIVED:", _hit_box)

	if invulnerable:
		return

	hp -= _hit_box.damage
	print("ENEMY HP:", hp)

	if hp > 0:
		enemy_damage.emit(_hit_box)
	else:
		enemy_destroyed.emit(_hit_box)


func _is_player_body(body: Node2D) -> bool:
	if body == self:
		return false

	if body is Enemy:
		return false

	if body.is_in_group("Player"):
		return true

	return false


func _on_detection_range_body_entered(body: Node2D) -> void:
	if not _is_player_body(body):
		return

	player = body
	player_detected = true

	print("PLAYER DETECTED: ", body.name)


func _on_detection_range_body_exited(body: Node2D) -> void:
	if body != player:
		return

	player = null
	player_detected = false

	print("PLAYER LOST")


func despawn() -> void:
	player = null
	player_detected = false
	velocity = Vector2.ZERO

	hide()
	process_mode = Node.PROCESS_MODE_DISABLED

	var body_shape := get_node_or_null("CollisionShape2D") as CollisionShape2D
	if body_shape != null:
		body_shape.set_deferred("disabled", true)

	var hit_shape := get_node_or_null("HitBox/CollisionShape2D") as CollisionShape2D
	if hit_shape != null:
		hit_shape.set_deferred("disabled", true)

	var hurt_shape := get_node_or_null("HurtBox/CollisionShape2D") as CollisionShape2D
	if hurt_shape != null:
		hurt_shape.set_deferred("disabled", true)

	if hit_box != null:
		hit_box.set_deferred("monitoring", false)

func respawn() -> void:
	hp = max_hp
	invulnerable = false

	player = null
	player_detected = false

	velocity = Vector2.ZERO
	global_position = spawn_position

	show()
	process_mode = Node.PROCESS_MODE_INHERIT

	var body_shape := get_node_or_null("CollisionShape2D") as CollisionShape2D
	if body_shape != null:
		body_shape.set_deferred("disabled", false)

	var hurt_shape := get_node_or_null("HurtBox/CollisionShape2D") as CollisionShape2D
	if hurt_shape != null:
		hurt_shape.set_deferred("disabled", false)

	if hit_box != null:
		hit_box.monitoring = false

	var hit_box_shape := get_node_or_null("HitBox/CollisionShape2D") as CollisionShape2D

	if hit_box_shape != null:
		hit_box_shape.disabled = true

	if state_machine != null:
		state_machine.initialize(self)
