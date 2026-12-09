class_name ReturnPoint
extends Resource

## Where to return after an interior or detour scene.

@export var scene_path: String
@export var spawn: StringName


static func create(scene_path: String, spawn: StringName) -> ReturnPoint:
	var point := ReturnPoint.new()
	point.scene_path = scene_path
	point.spawn = spawn
	return point