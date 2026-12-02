class_name TelaLeds
extends TelaPuzzle
## PAINEL DE LEDs — número binário (Comp 9). Roteiro 3.3, laboratório.
##
## A tela NÃO diz o número: o jogador precisa lembrar a data do trote, que estava no
## papel velho do quadro de avisos (também vai para as Notas do celular).
## O painel tem 8 LEDs. Cada LED aceso vale uma potência de 2:
##     128  64  32  16   8   4   2   1
## O valor é a soma dos acesos. O painel pede o DIA do trote (12 de março de 1998):
##     12 = 8 + 4  →  0 0 0 0 1 1 0 0

const BITS := 8
const ALVO := 12

var leds: Array[bool] = [false, false, false, false, false, false, false, false]   # leds[0] = o de 128
var _cursor := 0
var _luzes: Array[Panel] = []
var _valor: Label


## Converte os LEDs em número: cada LED aceso soma 2 elevado à posição dele.
func valor() -> int:
	var total := 0
	for i in BITS:
		if leds[i]:
			total += 1 << (BITS - 1 - i)   # 1 << n é o mesmo que 2^n
	return total


func _montar(p: Panel) -> void:
	p.position = Vector2(80, 50)
	p.size = Vector2(480, 260)
	p.add_theme_stylebox_override("panel", caixa(Color(0.06, 0.08, 0.07), Color(0.3, 0.6, 0.4), 3))
	dicas = ["O papel velho do quadro de avisos dizia a data do trote. Está nas Notas do celular.",
			"O trote foi no dia 12. Cada LED aceso soma o número escrito em cima dele.",
			"8 + 4 = 12: acenda o 8 e o 4 e aperte E."]
	p.add_child(texto("SERVIDOR — PAINEL DE ACESSO", FONTE_GRANDE, 16, Color(0.5, 1, 0.6), Vector2(0, 12), 480))
	p.add_child(texto("SENHA: O DIA DO TROTE DE 1998", FONTE, 16, Color(0.7, 0.9, 0.75), Vector2(0, 40), 480))
	for i in BITS:
		var x := 40 + i * 52
		p.add_child(texto(str(1 << (BITS - 1 - i)), FONTE_PEQUENA, 8, Color(0.5, 0.7, 0.55), Vector2(x, 76), 40))
		var luz := Panel.new()
		luz.position = Vector2(x + 6, 92)
		luz.size = Vector2(28, 28)
		p.add_child(luz)
		_luzes.append(luz)
	p.add_child(texto("Cada LED aceso soma o número escrito em cima dele.", FONTE, 16, Color(0.6, 0.8, 0.65), Vector2(0, 186), 480))
	_valor = texto("", FONTE_GRANDE, 24, Color.WHITE, Vector2(0, 140), 480)
	p.add_child(_valor)
	p.add_child(texto("<  > LED    ^ acender/apagar    E enviar    H dica    ESC sair", FONTE_PEQUENA, 8, Color(0.5, 0.7, 0.55), Vector2(0, 236), 480))
	_atualizar()


func _tecla(event: InputEvent) -> void:
	var d := direcao(event)
	if d.x != 0:
		_cursor = posmod(_cursor + d.x, BITS)
	elif d.y != 0:
		leds[_cursor] = not leds[_cursor]
	elif confirmou(event):
		if valor() == ALVO:
			resolver("Acesso liberado.")
		else:
			errar("Acesso negado.")
		return
	else:
		return
	tocar(SOM_MOVER)
	_atualizar()


func _atualizar() -> void:
	var binario := ""
	for i in BITS:
		binario += "1" if leds[i] else "0"
		var aceso := leds[i]
		var escolhido := i == _cursor
		_luzes[i].add_theme_stylebox_override("panel", caixa(
				Color(0.3, 1, 0.45) if aceso else Color(0.08, 0.15, 0.1),
				Color(1, 0.9, 0.5) if escolhido else Color(0.2, 0.35, 0.25), 3 if escolhido else 1))
	_valor.text = "%s  =  %d" % [binario, valor()]
