class_name Mural
extends RefCounted
## MURAL DE PISTAS — grafo dirigido acíclico (DAG) e ordenação topológica de Kahn (Comp 4).
##
## Cada FRAGMENTO de memória é um vértice. "A aconteceu antes de B" é uma aresta A → B.
## Dois grafos se juntam aqui:
##   • o da HISTÓRIA (dados/fragmentos.json, "antes"): o que aconteceu de verdade;
##   • o do JOGADOR: a linha do tempo que ele monta (cada cartão "antes" do seguinte).
## Se o jogador liga algo ao contrário (ex.: F17 antes de F13), a junção dos dois
## grafos ganha um CICLO: F13 → F16 → F17 → F13. Uma cronologia não pode ter ciclo,
## então isso é uma contradição. O algoritmo de Kahn descobre isso:
##   1. conta quantas setas chegam em cada vértice (grau de entrada);
##   2. põe numa fila quem tem grau 0 (nada acontece antes dele);
##   3. tira da fila, coloca na ordem e "apaga" as setas que saem dele;
##      quem ficar com grau 0 entra na fila;
##   4. se no fim sobrou vértice sem entrar na ordem, há um ciclo entre os que sobraram.
## Pares que a história não ordena podem ficar em qualquer ordem: o mural aceita
## mais de uma resposta certa.

const DADOS := "res://dados/fragmentos.json"

var textos := {}                 # "F01" → texto do cartão
var antes: Array = []            # arestas da história: [["F01", "F02"], ...]


func _init() -> void:
	var dados: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(DADOS))
	textos = dados.fragmentos
	antes = dados.antes


## Kahn. Recebe os vértices e as arestas; devolve
##   { "ordem": [...] , "ciclo": [vértices que não entraram na ordem] }
static func kahn(vertices: Array, arestas: Array) -> Dictionary:
	var grau := {}                # grau de entrada
	var saem := {}                # lista de adjacência: v → [vizinhos]
	for v in vertices:
		grau[v] = 0
		saem[v] = []
	for a in arestas:
		if not grau.has(a[0]) or not grau.has(a[1]):
			continue              # aresta com cartão que não está no mural
		saem[a[0]].append(a[1])
		grau[a[1]] += 1
	var fila: Array = []
	for v in vertices:
		if grau[v] == 0:
			fila.append(v)
	var ordem: Array = []
	while not fila.is_empty():
		var v = fila.pop_front()
		ordem.append(v)
		for w in saem[v]:
			grau[w] -= 1
			if grau[w] == 0:
				fila.append(w)
	var sobrou: Array = []
	for v in vertices:
		if not ordem.has(v):
			sobrou.append(v)
	return {"ordem": ordem, "ciclo": _so_o_ciclo(sobrou, saem)}


## Quem sobrou do Kahn está no ciclo OU depois dele. Para destacar só o ciclo,
## fazemos o contrário: tiramos, várias vezes, quem não aponta para ninguém que sobrou.
static func _so_o_ciclo(sobrou: Array, saem: Dictionary) -> Array:
	var resto := sobrou.duplicate()
	var mudou := true
	while mudou:
		mudou = false
		for v in resto.duplicate():
			var aponta := false
			for w in saem[v]:
				if resto.has(w):
					aponta = true
			if not aponta:
				resto.erase(v)
				mudou = true
	return resto


## Confere a linha do tempo do jogador (uma lista de ids, do mais antigo ao mais novo).
## Usa só os fragmentos que estão no mural (os que a Bia já encontrou).
func conferir(linha: Array, no_mural: Array) -> Dictionary:
	var arestas: Array = []
	for a in antes:                              # as da história...
		if no_mural.has(a[0]) and no_mural.has(a[1]):
			arestas.append(a)
	# A história também vale de forma indireta (F01 antes de F02 antes de F03 =>
	# F01 antes de F03), mesmo se um cartão do meio ainda não foi encontrado.
	for a in _fechamento():
		if no_mural.has(a[0]) and no_mural.has(a[1]) and not arestas.has(a):
			arestas.append(a)
	for i in range(linha.size() - 1):           # ...mais as do jogador
		arestas.append([linha[i], linha[i + 1]])
	return kahn(no_mural, arestas)


## Todas as relações "antes" da história, inclusive as indiretas (busca a partir de cada vértice).
func _fechamento() -> Array:
	var saem := {}
	for a in antes:
		if not saem.has(a[0]):
			saem[a[0]] = []
		saem[a[0]].append(a[1])
	var tudo: Array = []
	for origem in textos.keys():
		var visto := {}
		var pilha: Array = saem.get(origem, []).duplicate()
		while not pilha.is_empty():
			var v = pilha.pop_back()
			if visto.has(v):
				continue
			visto[v] = true
			tudo.append([origem, v])
			pilha.append_array(saem.get(v, []))
	return tudo


## Os fragmentos que a Bia já encontrou (flags "fragmento:F01"...).
func encontrados() -> Array:
	var lista: Array = []
	var ids: Array = textos.keys()
	ids.sort()
	for id in ids:
		if Historia.tem("fragmento:" + id):
			lista.append(id)
	return lista
