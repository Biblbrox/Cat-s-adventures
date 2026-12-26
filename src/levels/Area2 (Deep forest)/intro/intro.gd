extends "res://src/levels/level_base.gd"

var player: Player

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super._ready()
	print("Spawning mobs")
	player = Session.spawn_character(&"cat", self, $PlayerStartPosition.global_position, true)
	#Session.spawn_character(&"dog", self, $DogStartPosition.global_position)


func _on_final_marker_reached() -> void:
	print("_on_final_marker_reached")
	Events.level_completed.emit.call_deferred()
	player.set_physics_process(false)
