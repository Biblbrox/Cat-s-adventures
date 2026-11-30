extends Node

var player: Player

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	print("Spawning mobs")
	Session.spawn_character(&"dog", self, $DogStartPosition.global_position)
	player = Session.spawn_character(&"cat", self, $PlayerStartPosition.global_position, true)

func _on_event_area_event_area_entered(dialog_name) -> void:
	print("_on_event_area_event_area_entered")
	var dialog_started := not Events.dialog_requested.get_connections().is_empty()
	Events.dialog_requested.emit(dialog_name)
	# If scene run separatelly
	if not dialog_started and Dialogic.current_timeline == null:
		Dialogic.start(dialog_name)
		dialog_started = true
	if dialog_started or Dialogic.current_timeline != null:
		player.freeze()

func _on_final_marker_reached() -> void:
	print("_on_final_marker_reached")
	Events.level_completed.emit()
	player.set_physics_process(false)
