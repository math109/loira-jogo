class_name TelaCabos
extends TelaPuzzle
## REDE DE CABOS — caminho num grafo (Comp 1 e Comp 3). Roteiro 3.3, laboratório.
##
## Os pontos de rede são VÉRTICES numa grade 5 × 4 e os cabos são ARESTAS entre
## pontos vizinhos. Alguns cabos estão rompidos (arestas que não existem).
## O jogador leva a energia da tomada (canto de baixo, à esquerda) até o servidor
## (canto de cima, à direita), andando só por cabos inteiros.
## No fim, o jogo compara com o MENOR caminho, calculado por BFS.
## Pressão: a Loira está vindo. Há TEMPO segundos; no fim as luzes piscam e,
## se zerar, a Bia perde o caminho feito e o Medo sobe.

const COLUNAS := 5
const LINHAS := 4
const INICIO := Vector2i(0, 3)   # tomada
const FIM := Vector2i(4, 0)      # servidor
## Cabos rompidos: pares de pontos vizinhos sem ligação.
const ROMPIDOS := [
	[Vector2i(0, 3), Vector2i(1, 3)], [Vector2i(1, 2), Vector2i(2, 2)], [Vector2i(2, 2), Vector2i(2, 1)],
	[Vector2i(3, 0), Vector2i(4, 0)], [Vector2i(3, 1), Vector2i(4, 1)], [Vector2i(1, 1), Vector2i(1, 0)],
	[Vector2i(2, 3), Vector2i(3, 3)], [Vector2i(3, 2), Vector2i(3, 1)],
]

const TEMPO := 40.0
var vizinhos := {}            # lista de adjacência: ponto → [pontos ligados]
var _restante := TEMPO
var _acabou := false
var caminho: Array[Vector2i] = [INICIO]
var _desenho: Control
var _info: Label
const ORIGEM := Vector2(140, 66)
const PASSO := 70.0


func _montar(p: Panel) -> void:
	_criar_grafo()
	p.position = Vector2(40, 10)
	p.size = Vector2(560, 340)
	p.add_theme_stylebox_override("panel", caixa(Color(0.05, 0.06, 0.09), Color(0.35, 0.45, 0.7), 3))
	dicas = ["Cabos vermelhos com um buraco no meio estão rompidos: não dá para passar.",
			"Não dá para ir direto: no meio do caminho você precisa descer de volta para a fileira de baixo.",
			"Da tomada: cima, direita, baixo, direita, cima, direita, direita, cima, cima."]
	p.add_child(texto("REDE DO LABORATÓRIO", FONTE_GRANDE, 16, Color(0.6, 0.8, 1), Vector2(0, 10), 560))
	p.add_child(texto("Você é o ponto amarelo. Ande só por cabos inteiros até o SERVIDOR.", FONTE, 16, Color(0.75, 0.8, 0.9), Vector2(0, 32), 560))
	_desenho = Control.new()
	p.add_child(_desenho)
	_info = texto("", FONTE, 16, Color(1, 0.9, 0.6), Vector2(0, 300), 560)
	p.add_child(_info)
	p.add_child(texto("setas andar    E recomeçar    H dica    ESC sair", FONTE_PEQUENA, 8, Color(0.5, 0.55, 0.7), Vector2(0, 322), 560))
	_atualizar()


func _process(delta: float) -> void:
	if _acabou:
		return
	_restante -= delta
	_info.text = "Cabos usados: %d     Tempo: %d s" % [caminho.size() - 1, ceili(maxf(_restante, 0.0))]
	# Últimos 10 segundos: as luzes piscam (o painel fica escuro de vez em quando).
	painel.modulate = Color(0.45, 0.45, 0.55) if _restante < 10.0 and randf() < 0.12 else Color.WHITE
	if _restante <= 0.0:
		errar("As luzes apagam. Passos no corredor... você recomeça do zero.")
		Medo.subir(12.0)
		caminho = [INICIO]
		_restante = TEMPO
		_atualizar()


## Monta a lista de adjacência: cada ponto liga com os vizinhos de cima, baixo,
## esquerda e direita, menos os cabos rompidos.
func _criar_grafo() -> void:
	for x in COLUNAS:
		for y in LINHAS:
			var lista: Array[Vector2i] = []
			for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var outro: Vector2i = Vector2i(x, y) + d
				if outro.x < 0 or outro.y < 0 or outro.x >= COLUNAS or outro.y >= LINHAS:
					continue
				if _rompido(Vector2i(x, y), outro):
					continue
				lista.append(outro)
			vizinhos[Vector2i(x, y)] = lista


func _rompido(a: Vector2i, b: Vector2i) -> bool:
	for par in ROMPIDOS:
		if (par[0] == a and par[1] == b) or (par[0] == b and par[1] == a):
			return true
	return false


## BFS: o menor número de cabos entre dois pontos (a fila guarda quem visitar).
func menor_caminho(origem: Vector2i, destino: Vector2i) -> int:
	var distancia := {origem: 0}
	var fila: Array[Vector2i] = [origem]
	while not fila.is_empty():
		var atual: Vector2i = fila.pop_front()
		if atual == destino:
			return distancia[atual]
		for prox in vizinhos[atual]:
			if not distancia.has(prox):
				distancia[prox] = distancia[atual] + 1
				fila.append(prox)
	return -1   # sem caminho


func _tecla(event: InputEvent) -> void:
	var d := direcao(event)
	if confirmou(event):
		caminho = [INICIO]
		tocar(SOM_MOVER)
		_atualizar()
		return
	if d == Vector2i.ZERO:
		return
	var atual: Vector2i = caminho.back()
	var prox := atual + d
	if caminho.size() >= 2 and prox == caminho[caminho.size() - 2]:
		caminho.pop_back()           # voltar um passo
	elif vizinhos[atual].has(prox):
		if caminho.has(prox):
			return                   # não passa duas vezes pelo mesmo ponto
		caminho.append(prox)
	else:
		if prox.x >= 0 and prox.y >= 0 and prox.x < COLUNAS and prox.y < LINHAS:
			errar("Esse cabo está rompido.")
		return
	tocar(SOM_MOVER)
	_atualizar()
	if caminho.back() == FIM:
		_acabou = true
		painel.modulate = Color.WHITE
		var usados := caminho.size() - 1
		resolver("Servidor ligado! %d cabos (o menor caminho tem %d)." % [usados, menor_caminho(INICIO, FIM)])


func _ponto(v: Vector2i) -> Vector2:
	return ORIGEM + Vector2(v) * PASSO


func _atualizar() -> void:
	for filho in _desenho.get_children():
		filho.queue_free()
	for x in COLUNAS:
		for y in LINHAS:
			var a := Vector2i(x, y)
			for d in [Vector2i.RIGHT, Vector2i.DOWN]:
				var b: Vector2i = a + d
				if b.x >= COLUNAS or b.y >= LINHAS:
					continue
				var cabo := Line2D.new()
				cabo.width = 3
				cabo.points = [_ponto(a), _ponto(b)]
				cabo.default_color = Color(0.5, 0.15, 0.15, 0.6) if _rompido(a, b) else Color(0.35, 0.4, 0.55)
				if _rompido(a, b):   # cabo rompido: um buraco no meio
					var meio := (_ponto(a) + _ponto(b)) / 2.0
					var dir := (_ponto(b) - _ponto(a)).normalized() * 10.0
					cabo.points = [_ponto(a), meio - dir]
					var resto := Line2D.new()
					resto.width = 3
					resto.default_color = cabo.default_color
					resto.points = [meio + dir, _ponto(b)]
					_desenho.add_child(resto)
				_desenho.add_child(cabo)
	var energia := Line2D.new()       # o caminho do jogador, aceso
	energia.width = 5
	energia.default_color = Color(1, 0.85, 0.3)
	for v in caminho:
		energia.add_point(_ponto(v))
	_desenho.add_child(energia)
	for x in COLUNAS:
		for y in LINHAS:
			var v := Vector2i(x, y)
			var cor := Color(0.6, 0.65, 0.8)
			if v == INICIO: cor = Color(0.3, 1, 0.4)
			elif v == FIM: cor = Color(0.4, 0.7, 1)
			if v == caminho.back(): cor = Color(1, 0.9, 0.4)
			_desenho.add_child(bloco("", _ponto(v) - Vector2(7, 7), Vector2(14, 14), cor, Color.WHITE))
	_desenho.add_child(texto("TOMADA", FONTE_PEQUENA, 8, Color(0.3, 1, 0.4), _ponto(INICIO) + Vector2(-30, 12), 60))
	_desenho.add_child(texto("SERVIDOR", FONTE_PEQUENA, 8, Color(0.4, 0.7, 1), _ponto(FIM) + Vector2(12, -5), 60))
	_info.text = "Cabos usados: %d     Tempo: %d s" % [caminho.size() - 1, ceili(maxf(_restante, 0.0))]
