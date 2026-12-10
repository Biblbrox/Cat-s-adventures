extends Camera2D

@export var randomStrength: float = 5
@export var shakeFade: float = 5.0

var rng = RandomNumberGenerator.new()

var shake_strength: float = 0.0

func _ready():
	Events.dash_started.connect(apply_shake)

func apply_shake():
	shake_strength = randomStrength

func _process(delta):
	if shake_strength > 0:
		shake_strength = lerpf(shake_strength, 0, shakeFade * delta)
		offset = randomOffset()

func randomOffset() -> Vector2:
	return Vector2(0, rng.randf_range(-shake_strength, shake_strength))
