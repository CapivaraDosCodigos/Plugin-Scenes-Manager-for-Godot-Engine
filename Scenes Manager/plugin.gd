@tool
extends EditorPlugin

const AUTOLOAD_NAME: String = "SceneManager"
const AUTOLOAD_PATH: String = "res://addons/Scenes Manager/Scripts/scene_manager.gd"

func _enable_plugin() -> void:
	if FileAccess.file_exists(AUTOLOAD_PATH):
		add_autoload_singleton(AUTOLOAD_NAME, AUTOLOAD_PATH)
		return
		
	push_warning("Error, autoload not found.")

func _disable_plugin() -> void:
	remove_autoload_singleton(AUTOLOAD_NAME)
