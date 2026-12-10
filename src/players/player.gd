extends CharacterBody2D
class_name Player

signal hit

@export var speed = 400
var screen_size

var run_speed = 350
@export var jump_speed: float = -700.0
@export_range(0.0, 1.0) var jump_cut: float = 0.45
@export var coyote_time: float = 0.1
@export var jump_buffer_time: float = 0.1
@export var fall_gravity_multiplier: float = 1.5
@export var max_fall_speed: float = 1000.0
@export var dash_speed: float = 900.0
@export var dash_duration: float = 0.14
@export var dash_cooldown: float = 0.15
@export var dash_end_speed: float = 0.55
var gravity = 2500
@export var controlable = true

var base_position: Vector2 = Vector2.INF
@export_node_path("Camera2D") var camera_path: NodePath
@onready var _camera: Camera2D = get_node(camera_path)
@onready var _sprite: AnimatedSprite2D = $AnimatedSprite2D
var _sprite_base: Vector2

var _coyote := 0.0
var _jump_buffer := 0.0
var _jumping := false
var _dashing := false
var _dash_time := 0.0
var _dash_cooldown_left := 0.0
var _can_dash := true

func _on_dialog_started(_timeline: StringName) -> void:
	freeze()


func _on_dialog_finished() -> void:
	unfreeze()


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	screen_size = get_viewport_rect().size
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


func toggle_freeze():
	controlable = not controlable
	if not controlable:
		velocity = Vector2.ZERO


func get_input():
	velocity.x = 0
	if not controlable:
		return
	if Input.is_action_pressed('ui_right'):
		velocity.x += run_speed
	if Input.is_action_pressed('ui_left'):
		velocity.x -= run_speed

func _apply_dash():
	Events.dash_started.emit()
	var dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if dir == Vector2.ZERO:
		dir = Vector2(1.0 if $AnimatedSprite2D.flip_h else -1.0, 0.0)
	velocity = dir.normalized() * dash_speed
	_dashing = true
	_dash_time = dash_duration
	_dash_cooldown_left = dash_duration + dash_cooldown
	_can_dash = false
	_jumping = false
	_coyote = 0.0

func _try_dash() -> void:
	if not controlable or not _can_dash or _dash_cooldown_left > 0.0:
		return

	_apply_dash()

	

func handle_gravity(delta):
	_dash_cooldown_left = maxf(_dash_cooldown_left - delta, 0.0)

	if not controlable:
		_dashing = false

	if controlable and Input.is_action_just_pressed("dash"):
		_try_dash()

	if _dashing:
		_dash_time -= delta
		if _dash_time <= 0.0:
			_dashing = false
			velocity *= dash_end_speed
		move_and_slide()
		if is_on_floor():
			_can_dash = true
			_jumping = false
		return

	# Coyote time and jump buffering, measured frames after leaving/landing.
	if is_on_floor() and not _jumping:
		_can_dash = true
		_coyote = coyote_time
	else:
		_coyote = maxf(_coyote - delta, 0.0)

	if controlable and Input.is_action_just_pressed("jump"):
		_jump_buffer = jump_buffer_time
	else:
		_jump_buffer = maxf(_jump_buffer - delta, 0.0)

	if controlable and _jump_buffer > 0.0 and _coyote > 0.0:
		velocity.y = jump_speed
		_jump_buffer = 0.0
		_coyote = 0.0
		_jumping = true

	# Variable jump height: releasing early cuts the ascent.
	if controlable and _jumping and Input.is_action_just_released("jump") and velocity.y < 0.0:
		velocity.y *= jump_cut
		_jumping = false

	var gravity_scale := fall_gravity_multiplier if velocity.y > 0.0 else 1.0
	velocity.y = minf(velocity.y + gravity * gravity_scale * delta, max_fall_speed)
	get_input()
	move_and_slide()

	if is_on_floor() and velocity.y >= 0.0:
		_jumping = false

func _process(delta: float) -> void:
	if _camera:
		_sprite.position = _sprite_base + _camera.offset

func handle_movement():
	if velocity.x != 0:
		$AnimatedSprite2D.flip_h = velocity.x > 0
		if velocity.y == 0:
			$AnimatedSprite2D.animation = "walk"
		else:
			$AnimatedSprite2D.stop()
		$AnimatedSprite2D.play()
	elif velocity.y != 0:
		$AnimatedSprite2D.animation = "up"
		$AnimatedSprite2D.play()
	else:
		$AnimatedSprite2D.stop()

func _physics_process(delta):
	# happens at a fixed rate, 60 times per second by default. This is independent of your 
	# game's actual framerate, and keeps physics running smoothly. You should use it for anything
	# that involves the physics engine, like moving a body that collides with the environment.
	#
	handle_gravity(delta)
	handle_movement()



func play_animation(animation_name):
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


func start(pos):
	position = pos
	show()
	#$CollisionShape2D.disabled = false


func _on_body_entered(body: Node2D) -> void:
	return
	#hide()
	#hit.emit()
	#$CollisionShape2D.set_deferred("disabled", true)
