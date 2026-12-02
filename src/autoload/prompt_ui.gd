extends CanvasLayer

## Screen-space interaction prompt. Lives in an autoload so it also works when a
## level scene is run directly instead of through Main.

var _label: Label


func _ready() -> void:
	layer = 100

	_label = Label.new()
	_label.visible = false
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_label.offset_top = -92.0
	_label.offset_bottom = -52.0
	_label.add_theme_font_size_override("font_size", 20)
	_label.add_theme_color_override("font_color", Color.WHITE)
	_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	_label.add_theme_constant_override("shadow_offset_x", 2)
	_label.add_theme_constant_override("shadow_offset_y", 2)
	add_child(_label)

	Events.interaction_prompt_changed.connect(_on_prompt_changed)


func _on_prompt_changed(text: String) -> void:
	_label.text = text
	_label.visible = not text.is_empty()