extends Node

signal progress_scene_changed(progress_array: Array)
signal load_scene_finished

const LOADING_SCREEN: PackedTransition = preload("res://addons/Scenes Manager/Transitions/base_transition.tres")

var loaded_resource: PackedScene
var scene_path_load: String
var progress: Array = []

func _ready() -> void:
	set_process(false)


func _process(_delta: float) -> void:
	var load_status: ResourceLoader.ThreadLoadStatus = \
			ResourceLoader.load_threaded_get_status(scene_path_load, progress)
	
	progress_scene_changed.emit(progress[0])
	
	match load_status:
		ResourceLoader.THREAD_LOAD_INVALID_RESOURCE, ResourceLoader.THREAD_LOAD_FAILED:
			push_warning("Failed to load scene resource.")
			set_process(false)
			
		ResourceLoader.THREAD_LOAD_LOADED:
			loaded_resource = ResourceLoader.load_threaded_get(scene_path_load)
			set_process(false)
			
			if not loaded_resource is PackedScene:
				push_warning("Resource is not a scene: ", loaded_resource)
				load_scene_finished.emit()
				return
			
			get_tree().change_scene_to_packed(loaded_resource)
			load_scene_finished.emit()


func load_scene(scene_path: String, transition: PackedTransition = LOADING_SCREEN, use_sub_threads: bool = true) -> void:
	if is_processing():
		push_warning("There is already a scene being loaded at the moment.")
		return
	
	if not FileAccess.file_exists(scene_path):
		push_warning("There is no file in the path: ", scene_path)
		return
	
	if not transition:
		push_warning("Null or invalid transition")
		return
	
	var new_load_screen: CanvasTransition
	
	scene_path_load = scene_path
	new_load_screen = CanvasTransition.create_transition(transition)
	
	progress_scene_changed.connect(new_load_screen._on_progress_changed)
	load_scene_finished.connect(new_load_screen._on_load_finished)
	
	add_child(new_load_screen)
	
	await new_load_screen.loading_screen_ready
	
	_start_load_scene(use_sub_threads)


func _start_load_scene(use_sub_threads: bool = false) -> void:
	var state: Error = ResourceLoader.load_threaded_request(
			scene_path_load, "", use_sub_threads)
	
	if state == OK:
		set_process(true)
