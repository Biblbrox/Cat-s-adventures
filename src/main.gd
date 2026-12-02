extends Node

@export var mob_scene: PackedScene
const START_MENU_PATH := "res://src/start_menu.tscn"

var score
var current_level_path = "res://src/levels/area1/intro/intro.tscn"
var current_level: Node
var _return_stack: Array[Dictionary] = []

func _get_next_level() -> String:
	var file := current_level_path.get_file()
	if file == "intro.tscn":
		return "res://src/levels/area1/level1/level1.tscn"
	var result := RegEx.create_from_string("\\d+").search(file)
	if result:
		var next_idx := result.get_string().to_int() + 1
		var next_path := "res://src/levels/area1/level%d/level%d.tscn" % [next_idx, next_idx]
		if ResourceLoader.exists(next_path):
			return next_path
	return ""



# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	add_to_group("main")
	Events.level_completed.connect(on_level_completed)
	Events.scene_change_requested.connect(_on_scene_change_requested)
	Events.scene_back_requested.connect(_on_scene_back_requested)
	_load_level(current_level_path)

func _load_level(path: String, spawn_id: StringName = &"") -> void:
	print("Loading level %s at %s" % [path, spawn_id])


	var packed_scene := load(path) as PackedScene
	if packed_scene == null:
		push_error("Failed to load level: %s" % path)
		return

	var next_level := packed_scene.instantiate()
	next_level.set("spawn_id", spawn_id)

	if current_level != null:
		current_level.queue_free()

	current_level = next_level
	add_child(current_level)
	move_child(current_level, 0)

	current_level_path = path
	new_game()


func _on_scene_change_requested(target_scene: String, target_spawn: StringName,
		return_scene: String, return_spawn: StringName, remember_return: bool) -> void:
	if remember_return:
		_return_stack.append({"scene": current_level_path, "spawn": return_spawn})
	_load_level(target_scene, target_spawn)


func _on_scene_back_requested() -> void:
	if _return_stack.is_empty():
		return
	var previous: Dictionary = _return_stack.pop_back()
	_load_level(previous["scene"], previous["spawn"])




func on_level_completed() -> void:
	_on_continue_requested()
	# $HUD.show_level_complete()


# Player pressed Continue button, so the next level should load 
func _on_continue_requested() -> void:
	var next_path := _get_next_level()
	if next_path.is_empty():
		_on_menu_requested()   # no more levels
		return
	_load_level(next_path)
	$HUD.hide()


func _on_menu_requested() -> void:
	get_tree().change_scene_to_file(START_MENU_PATH)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	return


func game_over() -> void:
	$ScoreTimer.stop()
	$MobTimer.stop()
	$HUD.show_game_over()


func new_game() -> void:
	score = 0
	$HUD.update_score(score)
	get_tree().call_group("mobs", "queue_free")

func _on_score_timer_timeout() -> void:
	score += 1
	$HUD.update_score(score)


func _on_start_timer_timeout() -> void:
	$MobTimer.start()
	$ScoreTimer.start()


