class_name Grafo
extends Node2D
## GRAFO DO MAPA (Comp 1) — os caminhos por onde a Loira anda.
##
## Cada filho Marker2D deste nó é um VÉRTICE (um ponto do chão).
## As ARESTAS são criadas sozinhas: dois vértices se ligam se estão perto
## (até "distancia_maxima") e nenhuma parede ou móvel fica no meio (raio de visão).
## O resultado é uma LISTA DE ADJACÊNCIA: para cada vértice, a lista dos vizinhos.
##
##   vizinhos[3] = [2, 4, 11]   → do ponto 3 dá para andar direto até 2, 4 ou 11
##
## As buscas que usam o grafo:
##   • BFS com custo + fila de prioridade (Comp 2) → propagar_ruido(): o barulho
##     se espalha pelas arestas e perde força conforme a distância
##   • BFS simples → distancias_bfs(): quantos "saltos" até cada ponto (a fuga usa)
##   • A* (Comp 3) → caminho_a_estrela(): o caminho mais curto até a Bia
## As arestas têm PESO: a distância em pixels entre os dois pontos.
##
## F4 durante o jogo mostra/esconde o grafo e o caminho da Loira (bom para a apresentação).

@export var distancia_maxima := 150.0

var pontos: Array[Vector2] = []          # vértice i → posição
var vizinhos: Array = []                 # vértice i → Array[int] (lista de adjacência)
var caminho_debug: Array[Vector2] = []   # o último caminho do A*, só para desenhar
var mostrar := false


func _ready() -> void:
	for marcador in get_children():
		if marcador is Marker2D:
			pontos.append(marcador.global_position)
	# As arestas usam a física (raios); esperamos o primeiro quadro de física.
	await get_tree().physics_frame
	_criar_arestas()


func _criar_arestas() -> void:
	var espaco := get_world_2d().direct_space_state
	vizinhos.clear()
	for i in pontos.size():
		vizinhos.append([])
	for i in pontos.size():
		for j in range(i + 1, pontos.size()):
			if pontos[i].distance_to(pontos[j]) > distancia_maxima:
				continue
			var raio := PhysicsRayQueryParameters2D.create(pontos[i], pontos[j], 1)
			raio.exclude = _corpos_que_andam()
			if espaco.intersect_ray(raio).is_empty():     # nada no meio: aresta!
				vizinhos[i].append(j)
				vizinhos[j].append(i)                     # grafo não-direcionado


func _corpos_que_andam() -> Array[RID]:
	var lista: Array[RID] = []
	for corpo in get_tree().get_nodes_in_group("anda_no_grafo"):
		lista.append(corpo.get_rid())
	return lista


## O vértice mais perto de um ponto qualquer do mapa.
func mais_proximo(posicao: Vector2) -> int:
	var melhor := -1
	var menor := INF
	for i in pontos.size():
		var d := posicao.distance_squared_to(pontos[i])
		if d < menor:
			menor = d
			melhor = i
	return melhor


# ─────────────────────────────────────────────────────────────
# BFS — BUSCA EM LARGURA (Comp 2)
# Começa na origem e visita os vizinhos "em ondas": primeiro os de 1 salto,
# depois os de 2 saltos... Uma FILA garante essa ordem.
# Devolve um dicionário {vértice: número de saltos}, até "limite" saltos.
# ─────────────────────────────────────────────────────────────
func distancias_bfs(origem: int, limite := 999) -> Dictionary:
	var saltos := {origem: 0}
	var fila: Array[int] = [origem]
	while not fila.is_empty():
		var atual: int = fila.pop_front()           # tira do COMEÇO da fila
		if saltos[atual] >= limite:
			continue
		for v in vizinhos[atual]:
			if not saltos.has(v):                    # ainda não visitado
				saltos[v] = saltos[atual] + 1
				fila.push_back(v)                    # entra no FIM da fila
	return saltos


# ─────────────────────────────────────────────────────────────
# RUÍDO — BFS COM CUSTO E FILA DE PRIORIDADE (HEAP) (Comp 2)
# O barulho nasce no vértice da Bia com uma "intensidade" e anda pelas arestas.
# Cada aresta custa o seu tamanho em pixels, e a intensidade cai "perda" por pixel.
# A fila de prioridade (heap) sempre tira o vértice mais BARATO de chegar
# (com mais barulho), então cada vértice recebe a maior intensidade possível.
# Devolve {vértice: intensidade}, só com quem ainda ouve (> 0).
# ─────────────────────────────────────────────────────────────
func propagar_ruido(origem: int, intensidade: float, perda := 0.35) -> Dictionary:
	var custo := {origem: 0.0}
	var ouve := {}
	var heap := Heap.new()
	heap.inserir(0.0, origem)
	while not heap.vazio():
		var item: Array = heap.tirar_menor()      # [custo, vértice]
		var c: float = item[0]
		var atual: int = item[1]
		if c > custo[atual]:
			continue                               # já achamos um jeito mais barato
		var forca := intensidade - c * perda
		if forca <= 0.0:
			continue                               # o barulho morreu aqui
		ouve[atual] = forca
		for v in vizinhos[atual]:
			var novo: float = c + pontos[atual].distance_to(pontos[v])   # peso da aresta
			if novo < custo.get(v, INF):
				custo[v] = novo
				heap.inserir(novo, v)
	return ouve


## HEAP (min-heap) — uma árvore guardada num array: o pai do índice i fica em
## (i - 1) / 2 e os filhos em 2i + 1 e 2i + 2. O menor sempre fica no índice 0.
## Inserir e tirar custam O(log n), em vez de procurar na lista toda.
class Heap:
	var dados: Array = []          # cada item: [prioridade, valor]

	func vazio() -> bool:
		return dados.is_empty()

	func inserir(prioridade: float, valor) -> void:
		dados.append([prioridade, valor])
		var i := dados.size() - 1
		while i > 0:                                # sobe enquanto for menor que o pai
			var pai := int((i - 1) / 2.0)
			if dados[i][0] >= dados[pai][0]:
				break
			var t = dados[i]; dados[i] = dados[pai]; dados[pai] = t
			i = pai

	func tirar_menor() -> Array:
		var menor: Array = dados[0]
		var ultimo = dados.pop_back()
		if not dados.is_empty():
			dados[0] = ultimo
			var i := 0
			while true:                             # desce trocando com o filho menor
				var e := 2 * i + 1
				var d := e + 1
				var m := i
				if e < dados.size() and dados[e][0] < dados[m][0]: m = e
				if d < dados.size() and dados[d][0] < dados[m][0]: m = d
				if m == i:
					break
				var t = dados[i]; dados[i] = dados[m]; dados[m] = t
				i = m
		return menor


# ─────────────────────────────────────────────────────────────
# A* — CAMINHO MAIS CURTO (Comp 3)
#   g(n) = quanto já andou desde o início até n
#   h(n) = estimativa até o fim (distância em linha reta: nunca exagera)
#   f(n) = g(n) + h(n) → sempre abrimos primeiro o vértice com menor f
# Devolve a lista de posições do caminho (vazia se não houver).
# ─────────────────────────────────────────────────────────────
func caminho_a_estrela(inicio: int, fim: int) -> Array[Vector2]:
	var abertos: Array[int] = [inicio]   # vértices para olhar
	var veio_de := {}                    # para refazer o caminho no final
	var g := {inicio: 0.0}
	var f := {inicio: pontos[inicio].distance_to(pontos[fim])}

	while not abertos.is_empty():
		# pega o aberto com menor f (busca simples numa lista: fácil de entender)
		var atual := abertos[0]
		for v in abertos:
			if f[v] < f[atual]:
				atual = v
		if atual == fim:
			return _refazer(veio_de, atual)
		abertos.erase(atual)

		for v in vizinhos[atual]:
			var novo_g: float = g[atual] + pontos[atual].distance_to(pontos[v])
			if novo_g < g.get(v, INF):           # achamos um jeito melhor de chegar em v
				veio_de[v] = atual
				g[v] = novo_g
				f[v] = novo_g + pontos[v].distance_to(pontos[fim])
				if not abertos.has(v):
					abertos.append(v)
	return []


func _refazer(veio_de: Dictionary, atual: int) -> Array[Vector2]:
	var caminho: Array[Vector2] = [pontos[atual]]
	while veio_de.has(atual):
		atual = veio_de[atual]
		caminho.push_front(pontos[atual])
	caminho_debug = caminho
	queue_redraw()
	return caminho


# ─────────────────────────────────────────────────────────────
# DESENHO (F4)
# ─────────────────────────────────────────────────────────────
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F4:
		mostrar = not mostrar
		queue_redraw()


func _draw() -> void:
	if not mostrar:
		return
	for i in pontos.size():
		for j in vizinhos[i]:
			if j > i:
				draw_line(to_local(pontos[i]), to_local(pontos[j]), Color(0.4, 0.9, 1, 0.9), 2.0)
	for p in pontos:
		draw_circle(to_local(p), 4.0, Color(0.5, 0.95, 1))
	for k in range(caminho_debug.size() - 1):
		draw_line(to_local(caminho_debug[k]), to_local(caminho_debug[k + 1]), Color(1, 0.2, 0.2), 2.0)
