class_name Heart_GUI extends Control


@onready var sprite: Sprite2D = $Sprite2D

var value : int = 2 :
	set(_value):
		value = clampi(_value, 0, 2)
		update_sprite()



func _ready() -> void:
	update_sprite()


func update_sprite() -> void:
	if is_instance_valid(sprite):
		sprite.frame = clampi(value, 0, sprite.hframes * sprite.vframes - 1)
