extends Node

# Character list. They can be either player or a mob in the current scene.
const CHARACTERS := {
	&"dog": preload("res://data/characters/dog.tres"),
	&"cat": preload("res://data/characters/cat.tres"),
}

var characters: Dictionary = {}       # id -> spawned character

# Persistent story flags (dog present, one-shot dialogs, etc.).
var flags: Dictionary = {}
# Spawn id for the next scene when a level is loaded outside Main (standalone test).
var pending_spawn: StringName = &""


func set_flag(key: StringName, value: bool = true) -> void:
	flags[key] = value


func get_flag(key: StringName, default: bool = false) -> bool:
	return bool(flags.get(key, default))


func spawn_character(id: StringName, parent: Node, at: Vector2, playable: bool = false) -> Node2D:
	var def: CharacterDef = CHARACTERS[id]
	var c: Player = def.scene.instantiate()
	parent.add_child(c)
	# parent.move_child(c, 0)
	c.global_position = at
	c.z_index = 1
	characters[id] = c
	c.tree_exiting.connect(_on_character_exiting.bind(id, c))
	
	c.start(at)
	c.set_physics_process(true)
	c.freeze()
	if playable:
		c.unfreeze()
		var cam := c.get_node_or_null("PlayerCamera") as Camera2D
		if cam:
			cam.make_current()
	else:
		var cam := c.get_node_or_null("PlayerCamera") as Camera2D
		if cam:
			cam.enabled = false

	return c

func _on_character_exiting(id: StringName, c: Node) -> void:
	if characters.get(id) == c:
		characters.erase(id)
