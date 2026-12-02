class_name Esconderijo
extends Interagivel
## ESCONDERIJO — armário, cabine ou embaixo de uma mesa (GDD: furtividade).
## E entra, E sai. Escondida, a Bia some, não anda, a lanterna apaga e a Loira não a vê.
## Mas se a Loira estava caçando e perdeu a Bia ali perto, ela VISTORIA o
## esconderijo: a chance cresce com o Medo e com o tempo parada (loira.gd, Comp 9).

@export var ponto_de_saida := Vector2(0, 14)   # onde a Bia aparece ao sair (relativo ao esconderijo)
## Montagem — diálogo que toca na PRIMEIRA vez que a Bia se esconde aqui (ex.: o rádio
## do Seu Raimundo na biblioteca: "Respira devagar. Ela ouve até o coração.").
@export_file("*.json") var dialogo_primeira_vez := ""


## Escondida, o E sempre funciona (para sair), olhando para onde for.
func _pode_interagir() -> bool:
	if _bia and _bia.escondida:
		return not Dialogo.ativo
	return super._pode_interagir()


func interagir() -> void:
	if _bia == null:
		return
	if _bia.escondida:
		_sair()
	else:
		_entrar()


func _entrar() -> void:
	_bia.escondida = true
	_bia.tempo_escondida = 0.0
	_bia.velocity = Vector2.ZERO
	_bia.get_node("Sprite").hide()
	var lanterna := get_tree().get_first_node_in_group("lanterna")
	if lanterna and lanterna.ligada:
		lanterna.alternar()
	Avisos.mostrar("Escondida. E para sair.")
	if dialogo_primeira_vez != "" and not Historia.tem(_chave + ":escondeu"):
		Historia.marcar(_chave + ":escondeu")
		Dialogo.iniciar(dialogo_primeira_vez)


func _sair() -> void:
	_bia.escondida = false
	_bia.get_node("Sprite").show()
	_bia.global_position = global_position + ponto_de_saida
	_bia.reset_physics_interpolation()
