extends "res://src/levels/level_base.gd"

## Generic one-screen level template: spawns the cat and completes on the final marker.
## Story-specific levels extend or replace this.

var player: Player


func _ready() -> void:
	super._ready()
	player = Session.spawn_character(&"cat", self, get_spawn_position(), true)


func _on_final_marker_reached() -> void:
	Events.level_completed.emit()
	if player:
		player.set_physics_process(false)