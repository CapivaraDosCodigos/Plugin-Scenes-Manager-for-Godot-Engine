extends CanvasLayer
class_name CanvasTransition

const TRANSITION_NAME = "transition"

signal loading_screen_ready

@export var animation: AnimationPlayer
@export var screen: CanvasItem

func _ready() -> void:
	animation.play(TRANSITION_NAME)
	await animation.animation_finished
	loading_screen_ready.emit()


static func create_transition(transition: PackedTransition) -> CanvasTransition:
	if not transition:
		push_warning("Null transition package.")
		return null
	
	if not transition.scene:
		push_warning("null scene.")
		return null
	
	var canvas: CanvasTransition
	canvas = transition.scene.instantiate()
	
	if not transition.parameters.is_empty():
		canvas.set_shader_parameters(transition.parameters)
	
	return canvas


func set_shader_parameters(parameters: Dictionary[StringName, Variant]) -> void:
	for parameter: StringName in parameters.keys():
		screen.material.set("shader_parameter/" + parameter, parameters[parameter])


func _on_progress_changed(_new_value: float) -> void:
	pass


func _on_load_finished() -> void:
	animation.play_backwards(TRANSITION_NAME)
	await animation.animation_finished
	queue_free()
