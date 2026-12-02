class_name LevelPortal
extends Area2D

## Reusable scene transition trigger. Place at a location, set target_scene/spawn.
## Press Space (ui_accept) while inside. No per-level script needed.

@export_file("*.tscn") var target_scene: String
@export var target_spawn: StringName = &"Spawn_Default"
@export_file("*.tscn") var return_scene: String
@export var return_spawn: StringName = &"Spawn_Default"
@export var remember_return := false
@export var use_return_stack := false
@export var auto_trigger := false
@export var one_shot := false
@export var prompt_text := "Press Space to Enter"
## Flags applied through Session when the portal is used.
@export var flags_on_use: Dictionary = {}

var _inside := false
var _armed := false
var _used := false
var _prompt_shown := false


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	Events.dialog_started.connect(_on_dialog_started)
	Events.dialog_finished.connect(_on_dialog_finished)
	# Ignore the same input event that loaded this scene.
	await get_tree().create_timer(0.35).timeout
	_armed = true
	if _inside:
		_show_prompt()


func _on_dialog_started(_timeline: StringName) -> void:
	_hide_prompt()


func _on_dialog_finished() -> void:
	if _inside and _armed and not _used:
		_show_prompt()


func _on_body_entered(body: Node2D) -> void:
	if not body is Player or not body.controlable:
		return
	_inside = true
	if auto_trigger and _armed:
		_use()
	elif _armed:
		_show_prompt()


func _on_body_exited(body: Node2D) -> void:
	if body is Player:
		_inside = false
		_hide_prompt()


func _unhandled_input(event: InputEvent) -> void:
	if not _inside or not _armed or _used:
		return
	if DialogService.is_active():
		return
	if event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		_use()


func _use() -> void:
	if target_scene.is_empty() and not use_return_stack:
		return
	_used = true
	_hide_prompt()
	for key in flags_on_use.keys():
		Session.set_flag(StringName(key), bool(flags_on_use[key]))

	var main := get_tree().get_first_node_in_group("main")
	if main and main.has_method("_on_scene_change_requested"):
		if use_return_stack:
			Events.scene_back_requested.emit()
		else:
			Events.scene_change_requested.emit(target_scene, target_spawn, return_scene, return_spawn, remember_return)
		return

	# Standalone level run (no Main): switch scenes directly and pass the spawn id.
	if not target_scene.is_empty():
		Session.pending_spawn = target_spawn
		get_tree().change_scene_to_file(target_scene)


func _show_prompt() -> void:
	if _prompt_shown or prompt_text.is_empty():
		return
	_prompt_shown = true
	Events.interaction_prompt_changed.emit(prompt_text)


func _hide_prompt() -> void:
	if not _prompt_shown:
		return
	_prompt_shown = false
	Events.interaction_prompt_changed.emit("")
