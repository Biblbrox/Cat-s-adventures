class_name ParallaxTheme
extends Resource

@export var background: Texture2D
@export var weather: Texture2D
@export var landscape: Texture2D
@export var landscape_middle: Texture2D

@export var background_material: Material
@export var weather_material: Material
@export var landscape_material: Material
@export var landscape_middle_material: Material

@export var background_scale := Vector2(0.2, 0.2)
@export var weather_scale := Vector2(0.5, 1.0)
@export var landscape_scale := Vector2(0.5, 1.0)
@export var landscape_middle_scale := Vector2(0.6, 1.0)

@export var background_offset := Vector2.ZERO
@export var weather_offset := Vector2.ZERO
@export var landscape_offset := Vector2.ZERO
@export var landscape_middle_offset := Vector2.ZERO

