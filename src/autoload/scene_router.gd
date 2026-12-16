extends Node

## Owns scene transitions and the return stack. Works with Main when it exists,
## and falls back to SceneTree.change_scene_to_file for standalone level runs.

var _return_stack: Array[ReturnPoint] = []
var pending_spawn: StringName = &""


func go_to(target_scene: String, target_spawn: StringName = &"",
		remember_return := false, return_scene: String = "",
		return_spawn: StringName = &"") -> void:
	if target_scene.is_empty():
		return

	if remember_return:
		var scene_path := return_scene
		if scene_path.is_empty():
			scene_path = _current_world_scene()
		if not scene_path.is_empty():
			_return_stack.append(ReturnPoint.create(scene_path, return_spawn))

	_change_scene(target_scene, target_spawn)


func go_back() -> void:
	if _return_stack.is_empty():
		return
	var point: ReturnPoint = _return_stack.pop_back()
	_change_scene(point.scene_path, point.spawn)


func consume_pending_spawn() -> StringName:
	var spawn := pending_spawn
	pending_spawn = &""
	return spawn


func _current_world_scene() -> String:
	var main := get_tree().get_first_node_in_group("main")
	if main and main.has_method("get_current_level_path"):
		return main.get_current_level_path()
	var scene := get_tree().current_scene
	if scene:
		return scene.scene_file_path
	return ""


func _change_scene(path: String, spawn: StringName) -> void:
	if path.is_empty():
		return
	var main := get_tree().get_first_node_in_group("main")
	if main and main.has_method("load_world"):
		main.load_world(path, spawn)
		return

	# Standalone level run: swap the current scene and pass the spawn id through.
	pending_spawn = spawn
	get_tree().change_scene_to_file(path)