extends Player

func _ready() -> void:
	super._ready()

func _on_dialog_started(timeline: StringName) -> void:
	super._on_dialog_started(timeline)
	var player := Session.characters.get(&"cat") as Player
	if player == null:
		return
	$AnimatedSprite2D.flip_h = player.global_position.x > global_position.x

func handle_movement():
	if velocity.x != 0:
		$AnimatedSprite2D.flip_h = velocity.x > 0
		if velocity.y == 0 and velocity.x > 0:
			$AnimatedSprite2D.animation = "walk_right"
		elif velocity.y == 0 and velocity.x < 0:
			$AnimatedSprite2D.animation = "walk_left"
		else:
			$AnimatedSprite2D.stop()
		$AnimatedSprite2D.play()
	else:
		$AnimatedSprite2D.animation = "idle"
		$AnimatedSprite2D.play()

	controlable = false
	
	


