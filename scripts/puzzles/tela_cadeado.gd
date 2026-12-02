class_name TelaCadeado
extends TelaPuzzle
## O CADEADO DE 4 NÚMEROS. ← → escolhem o disco, ↑ ↓ giram, E tenta abrir.
## Girar um disco também é aritmética modular: depois do 9 vem o 0 (mod 10).

signal abriu

var senha := "0000"
var digitos: Array[int] = [0, 0, 0, 0]
var _disco := 0
var _rotulos: Array[Label] = []
var _caixas: Array[Panel] = []
var _mensagem: Label


func _montar(p: Panel) -> void:
	p.position = Vector2(200, 70)
	p.size = Vector2(240, 210)
	p.add_theme_stylebox_override("panel", caixa(Color(0.16, 0.17, 0.2), Color(0.6, 0.55, 0.35), 3))
	dicas = ["A senha está escrita no bilhete ao lado da grade, cifrada.",
			"Decifrado com a chave 3, o bilhete diz os números por extenso.",
			"ZERO OITO CINCO NOVE: 0 8 5 9."]
	p.add_child(texto("CADEADO", FONTE_GRANDE, 16, Color(0.85, 0.78, 0.5), Vector2(0, 12), 240))
	for i in 4:
		var c := Panel.new()
		c.position = Vector2(30 + i * 48, 60)
		c.size = Vector2(36, 56)
		p.add_child(c)
		_caixas.append(c)
		var l := texto("0", FONTE_GRANDE, 32, Color.WHITE, Vector2(0, 8), 36)
		c.add_child(l)
		_rotulos.append(l)
	_mensagem = texto("", FONTE, 16, Color(1, 0.55, 0.5), Vector2(0, 130), 240)
	p.add_child(_mensagem)
	p.add_child(texto("<  > disco   ^ v girar", FONTE_PEQUENA, 8, Color(0.6, 0.6, 0.7), Vector2(0, 166), 240))
	p.add_child(texto("E abrir   H dica   ESC sair", FONTE_PEQUENA, 8, Color(0.6, 0.6, 0.7), Vector2(0, 182), 240))
	_atualizar()


func _tecla(event: InputEvent) -> void:
	if event.is_action_pressed("ui_right") or event.is_action_pressed("mover_direita"):
		_disco = posmod(_disco + 1, 4)
	elif event.is_action_pressed("ui_left") or event.is_action_pressed("mover_esquerda"):
		_disco = posmod(_disco - 1, 4)
	elif event.is_action_pressed("ui_up") or event.is_action_pressed("mover_cima"):
		digitos[_disco] = posmod(digitos[_disco] + 1, 10)   # 9 → 0
	elif event.is_action_pressed("ui_down") or event.is_action_pressed("mover_baixo"):
		digitos[_disco] = posmod(digitos[_disco] - 1, 10)   # 0 → 9
	elif event.is_action_pressed("interagir") or event.is_action_pressed("ui_accept"):
		_tentar()
		return
	else:
		return
	_mensagem.text = ""
	tocar(SOM_MOVER)
	_atualizar()


func _atualizar() -> void:
	for i in 4:
		_rotulos[i].text = str(digitos[i])
		var escolhido := i == _disco
		_caixas[i].add_theme_stylebox_override("panel", caixa(
				Color(0.26, 0.24, 0.18) if escolhido else Color(0.08, 0.08, 0.1),
				Color(1, 0.9, 0.5) if escolhido else Color(0.35, 0.35, 0.4), 2))


func _tentar() -> void:
	var tentativa := ""
	for d in digitos:
		tentativa += str(d)
	if tentativa == senha:
		abriu.emit()
		resolver("Abriu!")
	else:
		tocar(SOM_ERRADO)
		_mensagem.text = "Não abriu."
		Medo.subir(4.0)     # errar dá nervoso
		var t := create_tween()   # o cadeado "treme"
		for dx in [6, -6, 4, -4, 0]:
			t.tween_property(painel, "position:x", 200.0 + dx, 0.04)
