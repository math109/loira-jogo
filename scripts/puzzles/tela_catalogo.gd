class_name TelaCatalogo
extends TelaPuzzle
## PUZZLE DO CATÁLOGO — tabela hash (Comp 8). Roteiro 2.2, biblioteca.
##
## O catálogo de 1998 guarda cada livro numa prateleira calculada pelo código:
##     prateleira = código mod 7          (7 prateleiras, de 0 a 6)
## É a mesma ideia do nosso inventário: a função de hash espalha as chaves pelos
## "baldes" e, quando duas caem no mesmo balde, elas ficam juntas numa lista
## (encadeamento). O registro mostra três exemplos; o jogador descobre a regra e
## procura o livro de "M. Duarte" (código 52). A prateleira certa está sem ele:
## o livro nunca voltou.

const PRATELEIRAS := 7
const CODIGO_MARINA := 52
## Os livros que voltaram para as estantes: [código, título]
const ACERVO := [[23, "Vidas Secas"], [45, "Dom Casmurro"], [61, "O Cortiço"],
		[14, "Iracema"], [30, "Capitães da Areia"], [9, "A Hora da Estrela"]]

var estantes: Array = []   # estantes[i] = lista (encadeamento) de livros da prateleira i
var escolhida := 0
var _caixas: Array[Panel] = []
var _conteudo: Label


## A função de hash do catálogo.
static func prateleira(codigo: int) -> int:
	return codigo % PRATELEIRAS


func _montar(p: Panel) -> void:
	for i in PRATELEIRAS:
		estantes.append([])
	for livro in ACERVO:
		estantes[prateleira(livro[0])].append(livro)   # cai no balde e entra na lista
	p.position = Vector2(60, 24)
	p.size = Vector2(520, 312)
	p.add_theme_stylebox_override("panel", caixa(Color(0.12, 0.1, 0.08), Color(0.55, 0.45, 0.3), 3))
	var cor := Color(0.9, 0.85, 0.7)
	dicas = ["Os três exemplos seguem a mesma regra. Compare o código com a prateleira.",
			"São 7 prateleiras (0 a 6). Divida o código por 7 e olhe o que SOBRA.",
			"52 ÷ 7 = 7, e sobram 3. O livro 52 iria para a prateleira 3."]
	p.add_child(texto("REGISTRO DO CATÁLOGO — 1998", FONTE_GRANDE, 16, Color(1, 0.85, 0.5), Vector2(0, 10), 520))
	p.add_child(texto("código 23  →  prateleira 2", FONTE, 16, cor, Vector2(0, 38), 520))
	p.add_child(texto("código 45  →  prateleira 3", FONTE, 16, cor, Vector2(0, 58), 520))
	p.add_child(texto("código 61  →  prateleira 5", FONTE, 16, cor, Vector2(0, 78), 520))
	p.add_child(texto("Descubra a regra antes de procurar: errar derruba livros e faz barulho.", FONTE_PEQUENA, 8, Color(0.7, 0.62, 0.5), Vector2(0, 96), 520))
	p.add_child(texto("Emprestado a M. DUARTE:  código 52  →  prateleira ?", FONTE, 16, Color(1, 0.7, 0.6), Vector2(0, 112), 520))
	for i in PRATELEIRAS:
		var b := bloco(str(i), Vector2(40 + i * 64, 140), Vector2(56, 40), Color(0.2, 0.16, 0.12), Color(0.4, 0.33, 0.25))
		p.add_child(b)
		_caixas.append(b)
	_conteudo = texto("", FONTE, 16, cor, Vector2(0, 192), 520)
	p.add_child(_conteudo)
	p.add_child(texto("<  > prateleira    E procurar aqui    H dica    ESC sair", FONTE_PEQUENA, 8, Color(0.6, 0.55, 0.45), Vector2(0, 292), 520))
	_atualizar()


func _tecla(event: InputEvent) -> void:
	var d := direcao(event)
	if d.x != 0:
		escolhida = posmod(escolhida + d.x, PRATELEIRAS)
		tocar(SOM_MOVER)
		_atualizar()
	elif confirmou(event):
		_procurar()


func _atualizar() -> void:
	for i in PRATELEIRAS:
		var ativo := i == escolhida
		_caixas[i].add_theme_stylebox_override("panel", caixa(
				Color(0.38, 0.3, 0.16) if ativo else Color(0.2, 0.16, 0.12),
				Color(1, 0.85, 0.5) if ativo else Color(0.4, 0.33, 0.25), 2 if ativo else 1))
	# Mostra o que tem na prateleira escolhida (a lista daquele balde).
	var nomes := []
	for livro in estantes[escolhida]:
		nomes.append("%d  %s" % [livro[0], livro[1]])
	_conteudo.text = "Prateleira %d:  %s" % [escolhida, ", ".join(nomes) if nomes.size() > 0 else "(vazia)"]


func _procurar() -> void:
	if escolhida != prateleira(CODIGO_MARINA):
		# Chutar tem risco: procurar na prateleira errada derruba livros. O barulho
		# entra no grafo da Loira (Aula 6) e ela pode vir investigar.
		errar("Livros caem da prateleira %d! O barulho ecoa pela biblioteca." % escolhida)
		Medo.subir(6.0)
		var bia := get_tree().get_first_node_in_group("bia")
		if bia == null:
			bia = get_tree().current_scene.get_node_or_null("Bia")
		if bia != null and bia.has_method("fazer_barulho"):
			bia.fazer_barulho(100.0)
		return
	# Prateleira certa: procura o 52 na lista do balde. Não está lá.
	var achou := false
	for livro in estantes[escolhida]:
		if livro[0] == CODIGO_MARINA:
			achou = true
	if not achou:
		_conteudo.text += "\n52 não está aqui. Nunca voltou para a estante."
		resolver("Está no carrinho de devolução.")
