extends CanvasLayer

@export var spread: float = 0.5
@export var flake_size: float = 0.5
@export var snow_color: Color = Color.WHITE
@export var transparency: float = 0.2
@export var speed: float = 0.5
@export var wind: float = 0.0
@export_range(1, 24) var layers: int = 12
@export var pattern_scale: float = 100.0

@onready var _snow: ColorRect = $Snow
@onready var _material: ShaderMaterial = _snow.material as ShaderMaterial


func _ready() -> void:
	_apply()


func _process(_delta: float) -> void:
	var camera := get_viewport().get_camera_2d()
	if camera == null or _material == null:
		return
	_material.set_shader_parameter("camera_center", camera.get_screen_center_position())
	_material.set_shader_parameter("camera_zoom", camera.zoom)
	_material.set_shader_parameter("viewport_size", get_viewport().get_visible_rect().size)


func _apply() -> void:
	if _material == null:
		return
	_material.set_shader_parameter("spread", spread)
	_material.set_shader_parameter("size", flake_size)
	_material.set_shader_parameter("snow_color", snow_color)
	_material.set_shader_parameter("snow_transparency", transparency)
	_material.set_shader_parameter("speed", speed)
	_material.set_shader_parameter("wind", wind)
	_material.set_shader_parameter("num_of_layers", layers)
	_material.set_shader_parameter("pattern_scale", pattern_scale)
