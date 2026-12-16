extends Camera2D

@export var randomStrength: float = 5
@export var shakeFade: float = 10.0

var rng = RandomNumberGenerator.new()

var shake_strength: float = 0.0
var shake_offset := Vector2.ZERO

func _ready():
	Events.dash_started.connect(apply_shake)
	process_priority = -10

func apply_shake():
	shake_strength = randomStrength

func _process(delta):
	if shake_strength > 0.0:
		shake_strength = move_toward(shake_strength, 0.0, shakeFade * delta)
		shake_offset = Vector2(0, rng.randf_range(-shake_strength, shake_strength))
	else:
		shake_offset = Vector2.ZERO

	offset = randomOffset()

func randomOffset() -> Vector2:
	return Vector2(0, rng.randf_range(-shake_strength, shake_strength))
