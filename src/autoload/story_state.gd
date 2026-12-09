extends Node

## Story progress that must survive scene changes

var dog_present := true
var aurum_missing := false
var dog_missing_pending := false
var dog_missing_seen := false
var dog_missing_inside_seen := false

var _seen_events: Dictionary = {}


func mark_event_seen(key: StringName) -> void:
	_seen_events[key] = true


func has_seen_event(key: StringName) -> bool:
	return bool(_seen_events.get(key, false))


func reset() -> void:
	dog_present = true
	aurum_missing = false
	dog_missing_pending = false
	dog_missing_seen = false
	dog_missing_inside_seen = false
	_seen_events.clear()
