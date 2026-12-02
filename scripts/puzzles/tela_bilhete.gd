class_name TelaBilhete
extends TelaPuzzle
## O BILHETE CIFRADO da porta da escada (roteiro, cena 1.5).
## O bilhete mostra letras embaralhadas. Com ← e → a Bia testa uma chave
## (quantas casas voltar no alfabeto) e vê o texto decifrado mudar na hora.
## Com a chave certa (3) aparece a senha do cadeado escrita por extenso.

signal decifrou

## O que está escrito no bilhete de verdade (a cifra é gerada no _ready).
const MENSAGEM := ["TRES VEZES", "ZERO OITO CINCO NOVE"]
const CHAVE_CERTA := 3

var cifrado: Array[String] = []
var chave := 0
var _linhas_decifradas: Array[Label] = []
var _rotulo_chave: Label
var _ja_decifrou := false


func _montar(p: Panel) -> void:
	dicas = ["Cada letra andou algumas casas no alfabeto. Teste chaves pequenas.",
			"Na chave certa, as duas linhas viram palavras em português.",
			"Chave 3: W volta três casas e vira T."]
	for linha in MENSAGEM:
		cifrado.append(Cifra.cifrar(linha, CHAVE_CERTA))
	# o papel amarelado
	p.position = Vector2(150, 40)
	p.size = Vector2(340, 280)
	p.add_theme_stylebox_override("panel", caixa(Color(0.86, 0.79, 0.6), Color(0.45, 0.36, 0.22), 3))
	var tinta := Color(0.22, 0.16, 0.12)
	p.add_child(texto("o bilhete", FONTE_PEQUENA, 8, Color(0.4, 0.32, 0.22), Vector2(0, 8), 340))
	for i in cifrado.size():
		p.add_child(texto(cifrado[i], FONTE_GRANDE, 16, tinta, Vector2(0, 30 + i * 24), 340))
	# a "régua" de decifrar
	var faixa := Panel.new()
	faixa.position = Vector2(14, 94)
	faixa.size = Vector2(312, 120)
	faixa.add_theme_stylebox_override("panel", caixa(Color(0.08, 0.09, 0.14), Color(0.55, 0.5, 0.75), 1))
	p.add_child(faixa)
	_rotulo_chave = texto("", FONTE_GRANDE, 16, Color(0.85, 0.82, 1.0), Vector2(0, 8), 312)
	faixa.add_child(_rotulo_chave)
	faixa.add_child(texto("cada letra volta essa qtd. de casas (mod 26)", FONTE_PEQUENA, 8, Color(0.6, 0.6, 0.75), Vector2(0, 30), 312))
	for i in cifrado.size():
		var l := texto("", FONTE_GRANDE, 16, Color.WHITE, Vector2(0, 52 + i * 26), 312)
		faixa.add_child(l)
		_linhas_decifradas.append(l)
	p.add_child(texto("<  > mudar chave     H dica     ESC guardar o bilhete", FONTE_PEQUENA, 8, Color(0.35, 0.27, 0.18), Vector2(0, 252), 340))
	_atualizar()


func _tecla(event: InputEvent) -> void:
	if event.is_action_pressed("ui_right") or event.is_action_pressed("mover_direita"):
		_mudar(1)
	elif event.is_action_pressed("ui_left") or event.is_action_pressed("mover_esquerda"):
		_mudar(-1)


func _mudar(passo: int) -> void:
	chave = posmod(chave + passo, Cifra.ALFABETO)   # depois da 25 volta para a 0
	tocar(SOM_MOVER)
	_atualizar()


func _atualizar() -> void:
	_rotulo_chave.text = "chave  < %d >" % chave
	for i in cifrado.size():
		_linhas_decifradas[i].text = Cifra.decifrar(cifrado[i], chave)
		_linhas_decifradas[i].add_theme_color_override("font_color",
				Color(1, 0.9, 0.5) if chave == CHAVE_CERTA else Color(0.75, 0.75, 0.8))
	if chave == CHAVE_CERTA and not _ja_decifrou:
		_ja_decifrou = true
		tocar(SOM_CERTO)
		decifrou.emit()
		resolveu.emit()
