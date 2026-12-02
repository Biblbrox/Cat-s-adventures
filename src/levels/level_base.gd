extends Node

## Base for level roots. Shows the exported level title on load, then fades it.

@export var level_title := ""
@export var title_hold := 1.7

## Set by Main before the level enters the tree. Names a Marker2D child
## (`Spawn_<id>`) where the player should appear.
var spawn_id: StringName = &""

const TITLE_SCENE := preload("res://src/ui/level_title.tscn")


func _ready() -> void:
	if spawn_id.is_empty() and not Session.pending_spawn.is_empty():
		spawn_id = Session.pending_spawn
		Session.pending_spawn = &""
	_show_level_title()


## Position for the requested spawn point, falling back to PlayerStartPosition.
func get_spawn_position(id: StringName = &"") -> Vector2:
	var key := id if not id.is_empty() else spawn_id
	if not key.is_empty():
		for marker_name in ["Spawn_" + String(key), String(key)]:
			var marker := get_node_or_null(marker_name) as Node2D
			if marker:
				return marker.global_position
	for fallback_name in ["PlayerStartPosition", "Spawn_Default", "Spawn_FromHouse"]:
		var fallback := get_node_or_null(fallback_name) as Node2D
		if fallback:
			return fallback.global_position
	return Vector2.ZERO


func _show_level_title() -> void:
	if level_title.is_empty():
		return
	var title := TITLE_SCENE.instantiate()
	add_child(title)
	title.show_title(level_title, title_hold)
