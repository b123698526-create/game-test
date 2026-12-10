class_name HurtBox
extends Area2D


signal damaged(hit_box: HitBox)


func _ready() -> void:
	monitoring = true
	monitorable = true

	if not area_entered.is_connected(_on_area_entered):
		area_entered.connect(_on_area_entered)


func _on_area_entered(area: Area2D) -> void:
	if area is HitBox:
		damaged.emit(area as HitBox)
