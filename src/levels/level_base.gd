extends Node

## Base for level roots. Shows the exported level title on load, then fades it.

@export var level_title := ""
@export var title_hold := 1.7

const TITLE_SCENE := preload("res://src/ui/level_title.tscn")


func _ready() -> void:
	_show_level_title()


func _show_level_title() -> void:
	if level_title.is_empty():
		return
	var title := TITLE_SCENE.instantiate()
	add_child(title)
	title.show_title(level_title, title_hold)
