extends CharacterBody2D
class_name Player

# Celeste-style movement adapted taken and modified from
# https://github.com/yusufkaanocak/Celeste-Movement

signal hit

# Movement constants adapted from the reference (which was authored for 60 Hz).
const ACCELERATION := 3000.0
const MAX_RUN_SPEED := 300.0
const MAX_FALL_SPEED := 1200.0
const JUMP_SPEED := 600.0
const MIN_JUMP_SPEED := 200.0
const COYOTE_TIME := 0.1
const JUMP_BUFFER_TIME := 0.16
const WALL_JUMP_X_SPEED := 300.0
const WALL_JUMP_LOCK_TIME := 0.16
const WALL_SLIDE_FACTOR := 0.8
const CLIMB_SPEED := 200.0
const GRAVITY := 2100.0
const DASH_SPEED := 600.0
const DASH_DURATION := 0.25

@export var controlable = true
@export_node_path("Camera2D") var camera_path: NodePath
@onready var _camera: Camera2D = (get_node_or_null(camera_path) as Camera2D) if not camera_path.is_empty() else null
@onready var _sprite: AnimatedSprite2D = $AnimatedSprite2D
var _sprite_base: Vector2

var _axis := Vector2.ZERO
var _facing := 1.0
var _coyote_timer := 0.0
var _jump_buffer_timer := 0.0
var _wall_jump_lock := 0.0
var _dash_time := 0.0
var _can_jump := false
var _is_dashing := false
var _has_dashed := false
var _is_grabbing := false
var _wall_sliding := false


func _on_dialog_started(_timeline: StringName) -> void:
	freeze()


func _on_dialog_finished() -> void:
	unfreeze()


func _ready() -> void:
	hide()
	Events.dialog_started.connect(_on_dialog_started)
	Events.dialog_finished.connect(_on_dialog_finished)
	_sprite_base = _sprite.position
	if DialogService.is_active():
		freeze()


func freeze() -> void:
	controlable = false


func unfreeze() -> void:
	controlable = true


func toggle_freeze() -> void:
	controlable = not controlable
	if not controlable:
		velocity = Vector2.ZERO


func _read_axis() -> void:
	_axis = Vector2.ZERO
	if not controlable:
		return
	_axis.x = float(int(Input.is_action_pressed("ui_right")) - int(Input.is_action_pressed("ui_left")))
	_axis.y = float(int(Input.is_action_pressed("ui_down")) - int(Input.is_action_pressed("ui_up")))
	_axis = _axis.normalized()


func _wall_in_front() -> bool:
	if is_on_wall():
		var normal := get_wall_normal()
		if normal.x * _facing < -0.5:
			return true
	return test_move(global_transform, Vector2(_facing * 3.0, 0.0))


func _jump() -> void:
	velocity.y = -JUMP_SPEED
	_can_jump = false
	_coyote_timer = 0.0
	_is_grabbing = false


func _wall_jump() -> void:
	velocity.x = -WALL_JUMP_X_SPEED * _facing
	velocity.y = -JUMP_SPEED
	_facing = -_facing
	_wall_jump_lock = WALL_JUMP_LOCK_TIME
	_is_grabbing = false
	_wall_sliding = false
	_can_jump = false
	_coyote_timer = 0.0


func _start_dash() -> void:
	var dir := _axis
	if dir == Vector2.ZERO:
		dir = Vector2(_facing, 0.0)
	velocity = dir.normalized() * DASH_SPEED
	_is_dashing = true
	_has_dashed = true
	_dash_time = DASH_DURATION
	_is_grabbing = false
	_wall_sliding = false
	Events.dash_started.emit()


func _horizontal_movement(delta: float) -> void:
	if _axis.x > 0.0:
		velocity.x = minf(velocity.x + ACCELERATION * delta, MAX_RUN_SPEED)
		_facing = 1.0
	elif _axis.x < 0.0:
		velocity.x = maxf(velocity.x - ACCELERATION * delta, -MAX_RUN_SPEED)
		_facing = -1.0
	else:
		velocity.x = lerpf(velocity.x, 0.0, 1.0 - pow(0.6, delta * 60.0))


func _update_wall() -> void:
	_wall_sliding = false
	if _is_dashing or _can_jump:
		_is_grabbing = false
		return

	if _wall_in_front():
		_wall_sliding = true
		if controlable and Input.is_action_pressed("grab"):
			_is_grabbing = true
			if _axis.y != 0.0:
				velocity.y = _axis.y * CLIMB_SPEED
			else:
				velocity.y = 0.0
		else:
			_is_grabbing = false
			velocity.y *= WALL_SLIDE_FACTOR
	else:
		_is_grabbing = false


func _physics_process(delta: float) -> void:
	_read_axis()

	if _wall_jump_lock > 0.0:
		_wall_jump_lock = maxf(_wall_jump_lock - delta, 0.0)

	if not _is_dashing and velocity.y <= MAX_FALL_SPEED:
		velocity.y = minf(velocity.y + GRAVITY * delta, MAX_FALL_SPEED)

	if controlable and Input.is_action_just_pressed("dash") and not _has_dashed:
		_start_dash()

	if _is_dashing:
		_dash_time -= delta
		if _dash_time <= 0.0:
			_is_dashing = false

	if is_on_floor():
		_can_jump = true
		_coyote_timer = 0.0
		_has_dashed = false
	else:
		_coyote_timer += delta
		if _can_jump and _coyote_timer > COYOTE_TIME:
			_can_jump = false

	_update_wall()

	if _wall_jump_lock <= 0.0 and not _is_dashing and not _is_grabbing:
		_horizontal_movement(delta)
	elif _is_grabbing:
		velocity.x = 0.0

	if controlable and Input.is_action_just_pressed("jump"):
		if _can_jump:
			_jump()
		elif _wall_in_front():
			_wall_jump()
		else:
			_jump_buffer_timer = JUMP_BUFFER_TIME

	if _jump_buffer_timer > 0.0:
		if is_on_floor():
			_jump()
			_jump_buffer_timer = 0.0
		else:
			_jump_buffer_timer -= delta

	if controlable and Input.is_action_just_released("jump") and velocity.y < -MIN_JUMP_SPEED:
		velocity.y = -MIN_JUMP_SPEED

	move_and_slide()
	handle_movement()


func _process(_delta: float) -> void:
	if _camera:
		_sprite.position = _sprite_base + _camera.offset


func handle_movement() -> void:
	if velocity.x != 0.0:
		$AnimatedSprite2D.flip_h = velocity.x > 0.0
		if velocity.y == 0.0:
			$AnimatedSprite2D.animation = "walk"
		else:
			$AnimatedSprite2D.stop()
		$AnimatedSprite2D.play()
	elif velocity.y != 0.0:
		$AnimatedSprite2D.animation = "up"
		$AnimatedSprite2D.play()
	else:
		$AnimatedSprite2D.stop()


func play_animation(animation_name: String) -> void:
	if animation_name == "walk_left":
		$AnimatedSprite2D.flip_h = true
		$AnimatedSprite2D.animation = "walk"
		$AnimatedSprite2D.play()
	elif animation_name == "walk_right":
		$AnimatedSprite2D.flip_h = false
		$AnimatedSprite2D.animation = "walk"
		$AnimatedSprite2D.play()
	elif animation_name == "idle":
		$AnimatedSprite2D.animation = "idle"
		$AnimatedSprite2D.play()


func start(pos: Vector2) -> void:
	position = pos
	show()


func _on_body_entered(_body: Node2D) -> void:
	return
