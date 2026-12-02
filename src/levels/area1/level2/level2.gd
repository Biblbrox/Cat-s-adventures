extends "res://src/levels/level_base.gd"

var player: Player


func _ready() -> void:
	super._ready()

	if Session.get_flag(&"dog_present", true):
		Session.spawn_character(&"dog", self, $DogStartPosition.global_position)

	player = Session.spawn_character(&"cat", self, get_spawn_position(), true)

	if Session.get_flag(&"dog_missing_pending", false) and not Session.get_flag(&"dog_missing_seen", false):
		Session.set_flag(&"dog_missing_pending", false)
		Session.set_flag(&"dog_missing_seen", true)
		_show_dog_missing()


func _show_dog_missing() -> void:
	await get_tree().create_timer(0.6).timeout
	Events.dialog_requested.emit(&"dog_missing")


func _on_final_marker_reached() -> void:
	Events.level_completed.emit()
	if player:
		player.set_physics_process(false)
