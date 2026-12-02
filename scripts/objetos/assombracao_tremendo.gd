extends Sprite2D
## A Loira assombração num reflexo: treme de lado e pisca, como imagem ruim no vidro.

var _base: Vector2
var _alfa: float


func _ready() -> void:
	_base = position
	_alfa = modulate.a


func _process(_delta: float) -> void:
	if not visible:
		return
	position = _base + Vector2(randf_range(-1.5, 1.5), randf_range(-0.5, 0.5))
	modulate.a = _alfa * (0.35 if randf() < 0.08 else 1.0)
