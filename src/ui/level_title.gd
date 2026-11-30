extends CanvasLayer

func show_title(text: String, hold: float = 1.7) -> void:
	$Center/Panel/Label.text = text
	$Center.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property($Center, "modulate:a", 1.0, 0.3)
	tween.tween_interval(hold)
	tween.tween_property($Center, "modulate:a", 0.0, 0.5)
	tween.tween_callback(queue_free)
