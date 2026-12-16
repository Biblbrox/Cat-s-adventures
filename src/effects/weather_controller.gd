extends Node

## Level-owned weather. In my idea, it should control all the weather, 
## but for now it controls fog only

@export var fog_scene: PackedScene = preload("res://src/effects/fog_effect.tscn")
@export var fade_in := 1.5
@export var fog_layer := 0

var _fog: CanvasLayer


func activate_fog() -> void:
	if _fog and is_instance_valid(_fog):
		return
	_fog = fog_scene.instantiate() as CanvasLayer
	_fog.layer = fog_layer
	add_child(_fog)
	if _fog.has_method("activate"):
		_fog.activate(fade_in)


func deactivate_fog() -> void:
	if _fog == null or not is_instance_valid(_fog):
		return
	if _fog.has_method("deactivate"):
		_fog.deactivate(fade_in)
