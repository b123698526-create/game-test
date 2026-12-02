class_name EnemyState
extends Node


var enemy: Enemy
var state_machine: EnemyStateMachine


func init() -> void:
	pass


func _ready() -> void:
	pass


func enter() -> void:
	pass


func exit() -> void:
	pass


func process(_delta: float) -> EnemyState:
	return null


func physics(_delta: float) -> EnemyState:
	return null


func animation_finished(_anim_name: StringName) -> void:
	pass
