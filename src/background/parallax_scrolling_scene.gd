@tool
extends Node2D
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

	return get_viewport_rect().size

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

	_set_layer(background, theme.background, theme.background_scale, spawn_origin)
	var weather_offset = spawn_origin + Vector2(0, 200)
	var landscape_middle_offset = spawn_origin + Vector2(0, 210)
	weather.autoscroll.x = weather_scroll
	_set_layer(landscape, theme.landscape, theme.landscape_scale, weather_offset, 3)
	_set_layer(landscape_middle, theme.landscape_middle, theme.landscape_middle_scale, landscape_middle_offset, 3)
	_set_layer(weather, theme.weather, theme.weather_scale, weather_offset)
	
	# _set_layer(landscape, theme.landscape, theme.landscape_scale, spawn_origin)


func _set_layer(layer: Parallax2D, tex: Texture2D, scroll: Vector2, at: Vector2, repeat_times: int = 1) -> void:
	layer.visible = tex != null
	layer.scroll_scale = scroll
	if tex:
		var sprite := Sprite2D.new()
		sprite.texture = tex
		sprite.position = at
		sprite.centered = true
		layer.add_child(sprite)
		layer.repeat_size = Vector2(tex.get_width(), 0)
		layer.repeat_times = repeat_times

func _clear_layer_children(layer: Parallax2D) -> void:
	if layer == null: return
	for child in layer.get_children():
		if child is Sprite2D:
			child.queue_free()
