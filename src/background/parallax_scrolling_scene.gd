@tool
extends CanvasLayer
class_name ParallaxBackprop

@export var theme: ParallaxTheme:
	set(value):
		theme = value
		if is_node_ready():
			_apply_theme()
@export var weather_scroll: float = 0.0

enum Style {
	NORMAL, 
	DARKER,
	DARK
}

@export var style: Style = Style.NORMAL:
	set(value):
		style = value
		if is_node_ready():
			_apply_style()

@onready var background: Parallax2D = $Background
@onready var weather: Parallax2D = $Weather
@onready var landscape: Parallax2D = $Landscape
@onready var landscape_middle: Parallax2D = $LandscapeMiddle

var _parallax_anchor: Vector2
var _has_parallax_anchor := false
var _weather_offset := 0.0

func _apply_style() -> void:
	var tint: Color

	match style:
		Style.NORMAL:
			tint = Color.WHITE

		Style.DARKER:
			tint = Color(0.65, 0.68, 0.78)

		Style.DARK:
			tint = Color(0.30, 0.32, 0.48)

	background.modulate = tint
	weather.modulate = tint
	landscape.modulate = tint
	landscape_middle.modulate = tint

func _get_viewport_size() -> Vector2:
	if Engine.is_editor_hint():
		return Vector2(
			ProjectSettings.get_setting("display/window/size/viewport_width"),
			ProjectSettings.get_setting("display/window/size/viewport_height")
		)

	return get_viewport().get_visible_rect().size

func _ready() -> void:
	_apply_theme()
	_apply_style()

func _apply_theme() -> void:
	if theme == null:
		return

	var screen_center: Vector2 = _get_viewport_size() / 2.0
	var spawn_origin: Vector2 = screen_center

	_clear_layer_children(background)
	_clear_layer_children(weather)
	_clear_layer_children(landscape)
	_clear_layer_children(landscape_middle)

	_set_layer(background, theme.background, theme.background_scale, spawn_origin + theme.background_offset, theme.background_material, 3)
	_set_layer(landscape, theme.landscape, theme.landscape_scale, spawn_origin + theme.landscape_offset, theme.landscape_material, 3)
	_set_layer(landscape_middle, theme.landscape_middle, theme.landscape_middle_scale, spawn_origin + theme.landscape_middle_offset, theme.landscape_middle_material, 3)
	_set_layer(weather, theme.weather, theme.weather_scale, spawn_origin + theme.weather_offset, theme.weather_material, 3)


func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	var camera := get_viewport().get_camera_2d()
	if camera == null:
		return
	var center := camera.get_screen_center_position()
	if not _has_parallax_anchor:
		_parallax_anchor = center
		_has_parallax_anchor = true
	var camera_delta := center - _parallax_anchor
	var zoom := camera.zoom
	_weather_offset += weather_scroll * delta
	_update_scroll(background, camera_delta, zoom)
	_update_scroll(landscape, camera_delta, zoom)
	_update_scroll(landscape_middle, camera_delta, zoom)
	_update_scroll(weather, camera_delta, zoom, _weather_offset)


func _update_scroll(layer: Parallax2D, camera_delta: Vector2, zoom: Vector2, extra_x: float = 0.0) -> void:
	if layer == null:
		return
	layer.scroll_offset = Vector2(-camera_delta.x * zoom.x * layer.scroll_scale.x + extra_x, 0.0)


func _set_layer(layer: Parallax2D, tex: Texture2D, scroll: Vector2, at: Vector2, material: Material, repeat_times: int = 1) -> void:
	layer.visible = tex != null
	layer.scroll_scale = scroll
	layer.follow_viewport = false
	layer.ignore_camera_scroll = true
	layer.screen_offset = Vector2.ZERO
	layer.position = Vector2.ZERO
	layer.scroll_offset = Vector2.ZERO
	if tex:
		var sprite := Sprite2D.new()
		sprite.texture = tex
		sprite.position = at
		sprite.centered = true
		sprite.material = material
		layer.add_child(sprite)
		layer.repeat_size = Vector2(tex.get_width(), 0)
		layer.repeat_times = repeat_times

func _clear_layer_children(layer: Parallax2D) -> void:
	if layer == null: return
	for child in layer.get_children():
		if child is Sprite2D:
			child.queue_free()
