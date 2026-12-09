extends "res://src/levels/level_template.gd"

@export var camera_bounds := Rect2(0, 0, 640, 360)

@onready var _exit_portal: LevelPortal = $ExitPortal


func _ready() -> void:
	super._ready()
	var camera := player.get_node_or_null("PlayerCamera") as Camera2D
	if camera:
		camera.limit_left = int(camera_bounds.position.x)
		camera.limit_top = int(camera_bounds.position.y)
		camera.limit_right = int(camera_bounds.end.x)
		camera.limit_bottom = int(camera_bounds.end.y)

	_exit_portal.used.connect(_on_exit_used)

	if not StoryState.dog_missing_inside_seen:
		StoryState.dog_missing_inside_seen = true
		_show_inside_dialog()


func _on_exit_used() -> void:
	StoryState.dog_present = false
	StoryState.aurum_missing = true
	StoryState.dog_missing_pending = true


func _show_inside_dialog() -> void:
	await get_tree().create_timer(0.7).timeout
	Events.dialog_requested.emit(&"dog_missing_inside")
