extends "res://src/levels/level_template.gd"


func _ready() -> void:
	super._ready()
	var camera := player.get_node_or_null("PlayerCamera") as Camera2D
	if camera:
		camera.limit_left = 0
		camera.limit_top = 0
		camera.limit_right = 640
		camera.limit_bottom = 360

	if not Session.get_flag(&"dog_missing_inside_seen", false):
		Session.set_flag(&"dog_missing_inside_seen", true)
		_show_inside_dialog()


func _show_inside_dialog() -> void:
	await get_tree().create_timer(0.7).timeout
	Events.dialog_requested.emit(&"dog_missing_inside")