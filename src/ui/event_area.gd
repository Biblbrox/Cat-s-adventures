extends Area2D

var hit = false
@export var one_shot = false
@export var dialog_name = ""
## Optional persistent key; once triggered it never fires again across scene reloads.
@export var event_key: StringName = &""

func _on_body_entered(body: Node2D) -> void:
	if one_shot and hit:
		return

	if body is Player:
		var player = body as Player
		if !player.controlable:
			return
		if event_key != &"" and StoryState.has_seen_event(event_key):
			return
		print("Player entered event area")
		if event_key != &"":
			StoryState.mark_event_seen(event_key)
		Events.dialog_requested.emit(StringName(dialog_name))
		hit = true
