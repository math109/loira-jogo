class_name TelaCarrinho
extends TelaPuzzle
## PUZZLE DO CARRINHO — pilha (Comp 6). Roteiro 2.2, biblioteca.
##
## Cada carrinho é uma PILHA: só dá para tirar o livro de cima (pop) e só dá para
## pôr um livro em cima (push). O livro da Marina está no fundo do carrinho de
## devolução. Regra dos carrinhos velhos: um livro maior não pode ficar em cima de
## um menor (senão a pilha tomba). E a patrulha passa perto: há poucos movimentos.

const MOVIMENTOS := 8
const NOMES := ["Devolução", "Carrinho 2", "Carrinho 3"]
## Livro = [título, tamanho]. O último da lista é o topo da pilha.
var pilhas: Array = [
	[["M. Duarte", 1], ["Atlas", 4], ["Enciclopédia", 3], ["Revista", 2]],
	[],
	[],
]
var _cursor := 0
var _na_mao: Array = []          # o livro levantado (vazio = nenhum)
var _restam := MOVIMENTOS
var _desenho: Control
var _info: Label


func _montar(p: Panel) -> void:
	p.position = Vector2(50, 20)
	p.size = Vector2(540, 320)
	p.add_theme_stylebox_override("panel", caixa(Color(0.1, 0.12, 0.1), Color(0.4, 0.55, 0.4), 3))
	dicas = ["O livro de cima do carrinho 3 pode ficar por baixo de um menor. Use os dois carrinhos vazios.",
			"O Atlas é o maior: ele só vai para um carrinho VAZIO. Libere um carrinho para ele.",
			"Revista→2, Enciclopédia→3, Revista→3 (em cima da Enciclopédia), Atlas→2, pegar M. Duarte."]
	p.add_child(texto("OS CARRINHOS DE LIVROS", FONTE_GRANDE, 16, Color(0.7, 1, 0.7), Vector2(0, 10), 540))
	p.add_child(texto("E pega o livro de cima, ← → leva até outro carrinho, E solta.", FONTE, 16, Color(0.8, 0.85, 0.8), Vector2(0, 34), 540))
	p.add_child(texto("Livro maior não pode ficar em cima de livro menor.", FONTE, 16, Color(0.8, 0.85, 0.8), Vector2(0, 54), 540))
	_desenho = Control.new()
	p.add_child(_desenho)
	_info = texto("", FONTE, 16, Color(1, 0.9, 0.6), Vector2(0, 262), 540)
	p.add_child(_info)
	p.add_child(texto("<  > carrinho    E pegar / soltar    H dica    ESC sair", FONTE_PEQUENA, 8, Color(0.55, 0.65, 0.55), Vector2(0, 300), 540))
	_atualizar()


func _tecla(event: InputEvent) -> void:
	var d := direcao(event)
	if d.x != 0:
		_cursor = posmod(_cursor + d.x, pilhas.size())
		tocar(SOM_MOVER)
		_atualizar()
	elif confirmou(event):
		if _na_mao.is_empty():
			_pegar()
		else:
			_soltar()


func _pegar() -> void:
	var pilha: Array = pilhas[_cursor]
	if pilha.is_empty():
		errar("Esse carrinho está vazio.")
		return
	_na_mao = pilha.pop_back()       # POP: sai o de cima
	if _na_mao[0] == "M. Duarte":
		_atualizar()
		resolver("O livro da Marina!")
		return
	tocar(SOM_MOVER)
	_atualizar()


func _soltar() -> void:
	var pilha: Array = pilhas[_cursor]
	if not pilha.is_empty() and pilha.back()[1] < _na_mao[1]:
		errar("Maior em cima de menor: a pilha tomba.")
		return
	pilha.push_back(_na_mao)         # PUSH: entra por cima
	_na_mao = []
	_restam -= 1
	tocar(SOM_MOVER)
	if _restam <= 0:
		_patrulha()
	_atualizar()


## Movimentos demais: a Loira passa perto, a Bia se assusta e arruma tudo de volta.
func _patrulha() -> void:
	errar("Passos no corredor... você congela e começa de novo.")
	Medo.subir(10.0)
	pilhas = [[["M. Duarte", 1], ["Atlas", 4], ["Enciclopédia", 3], ["Revista", 2]], [], []]
	_restam = MOVIMENTOS


func _atualizar() -> void:
	for filho in _desenho.get_children():
		filho.queue_free()
	for i in pilhas.size():
		var x := 50 + i * 160
		var ativo := i == _cursor
		_desenho.add_child(texto(NOMES[i], FONTE, 16, Color(1, 0.9, 0.5) if ativo else Color(0.7, 0.75, 0.7), Vector2(x - 10, 240), 140))
		_desenho.add_child(bloco("", Vector2(x, 228), Vector2(120, 8), Color(0.35, 0.35, 0.38), Color(0.5, 0.5, 0.55)))
		var pilha: Array = pilhas[i]
		for j in pilha.size():   # de baixo para cima
			_desenho.add_child(_livro(pilha[j], x, 228 - (j + 1) * 24))
		if ativo and not _na_mao.is_empty():   # o livro levantado flutua em cima
			_desenho.add_child(_livro(_na_mao, x, 228 - (pilha.size() + 1) * 24 - 16))
	_info.text = "Movimentos até a patrulha passar: %d" % _restam


func _livro(livro: Array, x: float, y: float) -> Panel:
	var largura: float = 72 + livro[1] * 12
	var cor := Color(0.6, 0.25, 0.25) if livro[0] == "M. Duarte" else Color(0.25, 0.3, 0.5)
	return bloco(livro[0], Vector2(x + (120 - largura) / 2.0, y), Vector2(largura, 22), cor, Color(0.9, 0.9, 0.9))
