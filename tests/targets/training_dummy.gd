extends StaticBody2D

## Reusable sandbox target; uses the existing HurtBox/HitBox contract.
@export_range(1, 100000) var max_health: int = 100
var health: int
@onready var health_label: Label = $HealthLabel
@onready var damage_label: Label = $DamageLabel

func _ready() -> void:
	$HurtBox.damaged.connect(_on_damaged)
	reset_target()

func _on_damaged(hit_box: HurtBox) -> void:
	take_damage(hit_box.damage)

func take_damage(amount: int) -> void:
	if health <= 0 or amount <= 0:
		return
	var applied := mini(health, amount)
	health -= applied
	damage_label.text = "-%d" % applied
	_update_display()

func reset_target() -> void:
	health = max_health
	damage_label.text = ""
	_update_display()

func _update_display() -> void:
	health_label.text = "%d / %d" % [health, max_health]
	$ColorRect.color = Color("#59616b") if health == 0 else Color("#c45d60")

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F7:
		reset_target()

var last_reset: int = 0

func _process(_delta: float) -> void:
	if OS.has_feature("web"):
		var touch = JavaScriptBridge.get_interface("gameTouch")
		if touch != null:
			var count := int(touch.reset)
			if count != last_reset:
				last_reset = count
				reset_target()
