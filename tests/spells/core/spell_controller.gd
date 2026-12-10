extends Node2D

const FIREBALL = preload("res://tests/spells/fireball/fireball.tscn")

signal cast_requested(origin: Vector2, direction: Vector2)
@export var spell: Resource
@onready var cast_point: Marker2D = $"../CastPoint"
var remaining: float = 0.0
var flash: float = 0.0
var aim: Vector2 = Vector2.RIGHT
var last_fire: int = 0

func _physics_process(delta: float) -> void:
	remaining = maxf(0.0, remaining - delta)
	flash = maxf(0.0, flash - delta)
	var offset := get_global_mouse_position() - global_position
	var fire := Input.is_action_just_pressed("attack")
	if OS.has_feature("web"):
		var touch = JavaScriptBridge.get_interface("gameTouch")
		if touch != null:
			if bool(touch.aiming):
				var point := Vector2(float(touch.aimX), float(touch.aimY)) * get_viewport_rect().size
				offset = get_canvas_transform().affine_inverse() * point - global_position
			var count := int(touch.fire)
			fire = fire or count != last_fire
			last_fire = count
	if offset.length_squared() > 0.01:
		aim = offset.normalized()
	cast_point.position = aim * 18.0
	if fire and remaining <= 0.0 and spell != null:
		remaining = float(spell.get("cooldown"))
		flash = 0.15
		cast_requested.emit(cast_point.global_position, aim)
		_spawn_fireball()
	$Status.text = "READY" if remaining <= 0.0 else "%.1fs" % remaining
	queue_redraw()

func _draw() -> void:
	draw_line(Vector2.ZERO, aim * 18.0, Color("#a78bfa"), 2.0)
	draw_circle(aim * 18.0, 5.0 if flash > 0.0 else 2.0, Color("#ffb347") if flash > 0.0 else Color("#a78bfa"))

func _spawn_fireball() -> void:
	var projectile = FIREBALL.instantiate()
	projectile.direction = aim
	projectile.damage = int(spell.get("damage"))
	projectile.speed = float(spell.get("projectile_speed"))
	projectile.lifetime = float(spell.get("projectile_lifetime"))
	# Spawn at caster center so the cast marker cannot skip thin walls.
	get_tree().current_scene.add_child(projectile)
	projectile.global_position = global_position
