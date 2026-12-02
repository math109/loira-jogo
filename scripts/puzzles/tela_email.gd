class_name TelaEmail
extends TelaPuzzle
## MEMÓRIA 3 — Marina escreve para a mãe (roteiro 3.2).
## A única ação é digitar: cada tecla escreve a PRÓXIMA PALAVRA. Na primeira frase,
## quando termina, Marina apaga tudo, letra por letra, sem que o jogador consiga
## impedir. Na segunda vez a frase é outra. E envia.

const VERDADE := "Mãe, aqui ninguém fala comigo. Eles riem do meu cabelo. Eu queria voltar pra"
const MENTIRA := "Mãe, tá tudo bem. A faculdade é linda. Beijo, sua Marina."

var _palavras: PackedStringArray
var _indice := 0
var _fase := 0             # 0 = escrevendo a verdade, 1 = apagando, 2 = a mentira, 3 = enviar
var _texto: Label
var _dica: Label


func _montar(p: Panel) -> void:
	p.position = Vector2(80, 50)
	p.size = Vector2(480, 250)
	p.add_theme_stylebox_override("panel", caixa(Color(0.06, 0.12, 0.06), Color(0.3, 0.8, 0.35), 3))
	p.add_child(texto("Para: Mãe          Assunto: oi", FONTE, 16, Color(0.4, 0.9, 0.45), Vector2(16, 12)))
	_texto = texto("", FONTE, 16, Color(0.6, 1, 0.6), Vector2(16, 44))
	_texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_texto.size = Vector2(448, 150)
	p.add_child(_texto)
	_dica = texto("qualquer tecla: digitar", FONTE_PEQUENA, 8, Color(0.4, 0.7, 0.45), Vector2(0, 226), 480)
	p.add_child(_dica)
	_palavras = VERDADE.split(" ")


## Esc não fecha: a memória só segue depois de enviar.
func _input(event: InputEvent) -> void:
	if not (event is InputEventKey or event is InputEventAction) or not event.is_pressed() or event.is_echo():
		return
	get_viewport().set_input_as_handled()
	match _fase:
		0, 2:
			_digitar()
		3:
			if confirmou(event):
				_fase = 4
				tocar(SOM_MOVER)
				resolver("Enviado.")


func _digitar() -> void:
	_texto.text += ("" if _indice == 0 else " ") + _palavras[_indice]
	_indice += 1
	tocar(SOM_MOVER)
	if _indice < _palavras.size():
		return
	if _fase == 0:
		_fase = 1
		_apagar()
	else:
		_fase = 3
		_dica.text = "E: enviar"


## Ela para. Apaga tudo, letra por letra. O jogador não consegue impedir.
func _apagar() -> void:
	_dica.text = ""
	await get_tree().create_timer(1.2, true, false, true).timeout
	while _texto.text.length() > 0:
		_texto.text = _texto.text.substr(0, _texto.text.length() - 1)
		await get_tree().create_timer(0.04, true, false, true).timeout
	await get_tree().create_timer(0.8, true, false, true).timeout
	_palavras = MENTIRA.split(" ")
	_indice = 0
	_fase = 2
	_dica.text = "qualquer tecla: digitar"
