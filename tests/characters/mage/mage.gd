extends CharacterBody2D

@export_range(10.0, 300.0) var move_speed: float = 100.0

func _physics_process(_delta: float) -> void:
	velocity = Input.get_vector("left", "right", "up", "down") * move_speed
	move_and_slide()
