extends Sprite2D
## A MARINA NO ESPELHO (roteiro 5.5). Ela fica do outro lado do vidro, tremendo
## de leve, e reage à resposta da Bia na escolha 6 (as flags vêm do diálogo):
##   desculpa / bilhete → fica calma e vai sumindo devagar
##   "não é culpa minha" → o espelho embaça: ela some de uma vez
##   gritou → fica vermelha e avança, encostando no vidro

var _tempo := 0.0
var _cor_base: Color


func _ready() -> void:
	_cor_base = modulate


func _process(delta: float) -> void:
	_tempo += delta
	if Historia.tem("confronto_desculpa") or Historia.tem("confronto_bilhete"):
		modulate.a = move_toward(modulate.a, 0.0, delta * 0.15)       # descansa
		return
	if Historia.tem("confronto_recuou"):
		modulate.a = move_toward(modulate.a, 0.0, delta * 2.0)        # o vidro embaça
		return
	if Historia.tem("confronto_gritou"):
		modulate = Color(2.0, 0.5, 0.5, 0.95)
		scale = scale.move_toward(Vector2(1.35, 1.35), delta * 0.6)   # encosta no vidro
		offset.x = randf_range(-1.0, 1.0)
		return
	# Antes da resposta: tremula como um reflexo ruim.
	modulate.a = _cor_base.a * (0.75 + 0.25 * sin(_tempo * 3.0)) * (0.6 if randf() < 0.03 else 1.0)
