extends CanvasLayer

@export var octaves: int = 8
@export var speed_1: float = 0.4
@export var speed_2: float = 0.15
@export var smoke_persistance: float = 2.5
@export var smoke_amplitude: float = 0.55
@export var smoke_starting_offset: float = 0.02
@export var world_scale: float = 0.001

@onready var _fog_rect: ColorRect = $Fog
@onready var _material: ShaderMaterial = _fog_rect.material as ShaderMaterial


func _ready() -> void:
	_apply()


func _process(_delta: float) -> void:
	var camera := get_viewport().get_camera_2d()
	if camera == null or _material == null:
		return
	_material.set_shader_parameter("camera_center", camera.get_screen_center_position())
	_material.set_shader_parameter("camera_zoom", camera.zoom)
	_material.set_shader_parameter("viewport_size", get_viewport().get_visible_rect().size)


func activate(duration := 0.0) -> void:
	visible = true
	_fog_rect.modulate.a = 0.0
	if duration <= 0.0:
		_fog_rect.modulate.a = 1.0
	else:
		create_tween().tween_property(_fog_rect, "modulate:a", 1.0, duration)


func deactivate(duration := 0.0) -> void:
	if duration <= 0.0:
		_fog_rect.modulate.a = 0.0
		visible = false
		return
	var tween := create_tween()
	tween.tween_property(_fog_rect, "modulate:a", 0.0, duration)
	await tween.finished
	visible = false


func _apply() -> void:
	if _material == null:
		return
	_material.set_shader_parameter("octaves", octaves)
	_material.set_shader_parameter("speed_1", speed_1)
	_material.set_shader_parameter("speed_2", speed_2)
	_material.set_shader_parameter("smoke_persistance", smoke_persistance)
	_material.set_shader_parameter("smoke_amplitude", smoke_amplitude)
	_material.set_shader_parameter("smoke_starting_offset", smoke_starting_offset)
	_material.set_shader_parameter("world_scale", world_scale)