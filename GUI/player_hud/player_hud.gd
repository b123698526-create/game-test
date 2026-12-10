extends CanvasLayer

var hearts: Array[Heart_GUI] = []


func _ready() -> void:
	for child in $Control/HFlowContainer.get_children():
		if child is Heart_GUI:
			hearts.append(child)
			child.visible = false


func update_hp(hp: int, max_hp: int) -> void:
	update_max_hp(max_hp)
	var safe_hp := clampi(hp, 0, maxi(max_hp, 0))
	for i in hearts.size():
		update_hearts(i, safe_hp)


func update_hearts(index: int, hp: int) -> void:
	if index < 0 or index >= hearts.size():
		return
	hearts[index].value = clampi(hp - index * 2, 0, 2)


func update_max_hp(max_hp: int) -> void:
	# 每顆心代表兩點 HP，奇數上限需保留半顆心。
	var heart_count := ceili(maxi(max_hp, 0) / 2.0)
	for i in hearts.size():
		hearts[i].visible = i < heart_count
