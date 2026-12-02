extends Node

signal dialog_requested(dialog_name: StringName)
signal dialog_started(dialog_name: StringName)
signal dialog_finished
signal level_completed
signal player_spawned(player: Node2D)
signal scene_change_requested(target_scene: String, target_spawn: StringName, return_scene: String, return_spawn: StringName, remember_return: bool)
signal scene_back_requested
signal interaction_prompt_changed(text: String)
