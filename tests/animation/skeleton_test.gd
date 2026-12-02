extends Node2D

@onready var player: AnimationPlayer = $AnimationPlayer

func _ready() -> void:
	player.animation_finished.connect(_on_finished)
	_play("idle")

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_1: _play("idle")
			KEY_2: _play("walk")
			KEY_3: _play("cast")

func _play(name_to_play: String) -> void:
	player.stop()
	for bone in $Skeleton2D.find_children("*", "Bone2D", true, false):
		bone.rotation = 0.0
	player.play(name_to_play)
	$Status.text = name_to_play.to_upper()

func _on_finished(_name: StringName) -> void:
	_play("idle")
