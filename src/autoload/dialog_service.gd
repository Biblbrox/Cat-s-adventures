extends Node

## Owns Dialogic: starts requested timelines and broadcasts started/finished so
## gameplay nodes never depend on Dialogic directly.

var _active := false


func _ready() -> void:
	Events.dialog_requested.connect(_on_dialog_requested)
	Dialogic.timeline_ended.connect(_on_timeline_ended)


func _on_dialog_requested(timeline: StringName) -> void:
	if _active:
		return
	_active = true
	Events.dialog_started.emit(timeline)
	Dialogic.start(timeline)


func _on_timeline_ended() -> void:
	_active = false
	Events.dialog_finished.emit()


func is_active() -> bool:
	return _active
