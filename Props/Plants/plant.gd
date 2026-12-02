class_name plant extends Node2D # 植物節點，繼承 Node2D




func _ready() -> void :
	$HurtBox.damaged.connect( TakeDamage ) # 綁定 HurtBox 的受傷信號到自身處理


func TakeDamage( _hit_box : HitBox ) -> void: # 收到傷害時的處理
	queue_free()  
