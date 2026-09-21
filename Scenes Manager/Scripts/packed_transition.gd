extends Resource
class_name PackedTransition

@export var scene: PackedScene
@export var parameters: Dictionary[StringName, Variant] = {}

func _init(_scene: PackedScene = null, _parameters: Dictionary[StringName, Variant] = {}) -> void:
	scene = _scene
	parameters = _parameters
