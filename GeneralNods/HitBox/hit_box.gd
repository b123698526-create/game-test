class_name HitBox
extends Area2D


@export var damage: int = 1


func _ready() -> void:
	# 保留各場景設定的 monitorable，避免覆蓋玩家的初始關閉狀態。
	monitoring = false
