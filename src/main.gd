extends Node

const START_MENU_PATH := "res://src/ui/start_menu.tscn"

var current_level_path = "res://src/levels/area1/intro/intro.tscn"
var current_level: Node


func _get_next_level() -> String:
	var file := current_level_path.get_file()
	if file == "intro.tscn":
		return "res://src/levels/area1/level1/level1.tscn"
	var result := RegEx.create_from_string("\\d+").search(file)
	if result:
		var next_idx := result.get_string().to_int() + 1
		var next_path := "res://src/levels/area1/level%d/level%d.tscn" % [next_idx, next_idx]
		if ResourceLoader.exists(next_path):
			return next_path
	return ""


func _ready() -> void:
	add_to_group("main")
	Events.level_completed.connect(on_level_completed)
	_load_level(current_level_path)
	get_viewport().canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST


func load_world(path: String, spawn_id: StringName = &"") -> void:
	_load_level(path, spawn_id)


func get_current_level_path() -> String:
	return current_level_path


func _load_level(path: String, spawn_id: StringName = &"") -> void:
	print("Loading level %s at %s" % [path, spawn_id])

	var packed_scene := load(path) as PackedScene
	if packed_scene == null:
		push_error("Failed to load level: %s" % path)
		return

	var next_level := packed_scene.instantiate()
	next_level.set("spawn_id", spawn_id)

	if current_level != null:
		current_level.queue_free()

	current_level = next_level
	add_child(current_level)
	move_child(current_level, 0)

	current_level_path = path


func on_level_completed() -> void:
	var next_path := _get_next_level()
	if next_path.is_empty():
		_on_menu_requested()
		return
	_load_level(next_path)


func _on_menu_requested() -> void:
	get_tree().change_scene_to_file(START_MENU_PATH)
