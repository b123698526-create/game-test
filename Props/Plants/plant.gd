class_name plant extends Node2D


func _ready() -> void:
	$HurtBox.damaged.connect(TakeDamage)


func TakeDamage(_hit_box: HitBox) -> void:
	queue_free()
