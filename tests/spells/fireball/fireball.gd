extends HurtBox

var direction: Vector2 = Vector2.RIGHT
var speed: float = 180.0
var lifetime: float = 2.0

func _ready() -> void:
	# Unlike melee HitBox, this projectile also monitors walls and targets.
	monitoring = true
	body_entered.connect(_on_wall)
	area_entered.connect(_on_target)

func _physics_process(delta: float) -> void:
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()
		return
	global_position += direction * speed * delta

func _on_wall(_body: Node2D) -> void:
	queue_free()

func _on_target(area: Area2D) -> void:
	if area is HitBox:
		area.Take_Damage(self)
		queue_free()

func _draw() -> void:
	draw_circle(Vector2.ZERO, 5.0, Color("#ff762b"))
	draw_circle(Vector2.ZERO, 2.5, Color("#ffe0a0"))