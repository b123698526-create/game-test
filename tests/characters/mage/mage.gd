extends CharacterBody2D

@export_range(10.0, 300.0) var move_speed: float = 100.0

func _physics_process(_delta: float) -> void:
	var movement := Input.get_vector("left", "right", "up", "down")
	if OS.has_feature("web"):
		var touch = JavaScriptBridge.get_interface("gameTouch")
		if touch != null:
			movement = (movement + Vector2(float(touch.x), float(touch.y))).limit_length()
	velocity = movement * move_speed
	move_and_slide()
