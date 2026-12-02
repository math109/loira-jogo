class_name TelaMural
extends TelaPuzzle
## A TELA DO MURAL (Aula 8). A lógica do grafo está em scripts/mural/mural.gd.
## O jogador escolhe os cartões na ordem em que as coisas aconteceram. Cada cartão
## novo cria uma aresta "o anterior aconteceu antes deste". A cada escolha o Kahn
## confere tudo; uma contradição (ciclo) fica em vermelho até ser desfeita.
## Com todos os 20 cartões em ordem, o título "A LOIRA" vira "MARINA DUARTE".

const TOTAL := 20
const LINHAS_VISIVEIS := 11

var mural := Mural.new()
var no_mural: Array = []          # os fragmentos que a Bia já encontrou
var linha: Array = []             # a linha do tempo do jogador
var ciclo: Array = []             # cartões da contradição atual
var _cursor := 0
var _titulo: Label
var _cartoes: Array[Label] = []
var _tempo: Array[Label] = []
var _status: Label


func _montar(p: Panel) -> void:
	no_mural = mural.encontrados()
	var salva = Historia.flags.get("mural_linha", [])   # a linha volta como estava
	for id in salva:
		if no_mural.has(id):
			linha.append(id)
	dicas = ["Comece pela chegada da Marina e termine no que veio depois daquela noite.",
			"O que aconteceu na noite do trote segue a ordem das batidas na porta.",
			"Duas coisas da mesma época podem ficar em qualquer ordem entre elas."]
	p.position = Vector2(8, 6)
	p.size = Vector2(624, 348)
	p.add_theme_stylebox_override("panel", caixa(Color(0.16, 0.13, 0.1), Color(0.55, 0.42, 0.28), 3))
	_titulo = texto("A LOIRA", FONTE_GRANDE, 24, Color(0.75, 0.2, 0.22), Vector2(0, 4), 624)
	p.add_child(_titulo)
	p.add_child(texto("Ligue os cartões na ordem em que as coisas aconteceram.", FONTE, 16, Color(0.85, 0.8, 0.7), Vector2(0, 32), 624))
	p.add_child(texto("CARTÕES (%d de %d encontrados)" % [no_mural.size(), TOTAL], FONTE_PEQUENA, 8, Color(0.75, 0.62, 0.45), Vector2(16, 56)))
	p.add_child(texto("LINHA DO TEMPO  (antes → depois)", FONTE_PEQUENA, 8, Color(0.75, 0.62, 0.45), Vector2(320, 56)))
	for i in LINHAS_VISIVEIS:
		var c := texto("", FONTE, 16, Color.WHITE, Vector2(16, 70 + i * 21))
		p.add_child(c)
		_cartoes.append(c)
		var t := texto("", FONTE, 16, Color.WHITE, Vector2(320, 70 + i * 21))
		p.add_child(t)
		_tempo.append(t)
	_status = texto("", FONTE, 16, Color(0.8, 0.8, 0.7), Vector2(0, 304), 624)
	p.add_child(_status)
	p.add_child(texto("^ v cartão    E pôr na linha do tempo    < tirar o último    H dica    ESC sair", FONTE_PEQUENA, 8, Color(0.6, 0.52, 0.42), Vector2(0, 330), 624))
	_conferir(false)


func _tecla(event: InputEvent) -> void:
	var d := direcao(event)
	if no_mural.is_empty():
		return
	if d.y != 0:
		_cursor = posmod(_cursor + d.y, no_mural.size())
		tocar(SOM_MOVER)
	elif d.x < 0:
		if linha.is_empty():
			return
		linha.pop_back()
		tocar(SOM_MOVER)
		_conferir(false)
	elif confirmou(event):
		var id: String = no_mural[_cursor]
		if linha.has(id):
			return
		linha.append(id)
		_conferir(true)
	else:
		return
	_atualizar()


## Roda o Kahn com a história + a linha do jogador e mostra o resultado.
func _conferir(acabou_de_ligar: bool) -> void:
	Historia.marcar("mural_linha", linha.duplicate())
	var r: Dictionary = mural.conferir(linha, no_mural)
	ciclo = r.ciclo
	if not ciclo.is_empty():
		_status.text = "Essa ligação não faz sentido: " + ", ".join(ciclo)
		_status.add_theme_color_override("font_color", Color(1, 0.45, 0.4))
		if acabou_de_ligar:
			errar()
	elif no_mural.size() > 0 and linha.size() == no_mural.size():
		_fim()
	else:
		_status.text = "Kahn: a cronologia não tem contradição (%d cartões ligados)." % linha.size()
		_status.add_theme_color_override("font_color", Color(0.8, 0.8, 0.7))
		if acabou_de_ligar:
			tocar(SOM_MOVER)
	_atualizar()


## Todos os cartões encontrados estão na linha, sem ciclo.
func _fim() -> void:
	if no_mural.size() < TOTAL:
		Historia.marcar("mural_parcial")
		_status.text = "Por enquanto, a história faz sentido. Faltam %d cartões." % (TOTAL - no_mural.size())
		_status.add_theme_color_override("font_color", Color(1, 0.9, 0.6))
		resolveu.emit()
		return
	# Mural completo: a lenda ganha nome.
	Historia.marcar("mural_completo")
	_titulo.text = "MARINA DUARTE"
	_titulo.add_theme_color_override("font_color", Color(1, 0.9, 0.65))
	_status.text = ""
	resolver("A história inteira. Agora ela tem um nome.")


func _atualizar() -> void:
	# Cartões: uma "janela" de LINHAS_VISIVEIS que acompanha o cursor.
	var inicio := clampi(_cursor - LINHAS_VISIVEIS / 2, 0, maxi(no_mural.size() - LINHAS_VISIVEIS, 0))
	for i in LINHAS_VISIVEIS:
		var k := inicio + i
		var l := _cartoes[i]
		if k >= no_mural.size():
			l.text = "" if not no_mural.is_empty() or i > 0 else "(nenhum cartão ainda)"
			continue
		var id: String = no_mural[k]
		l.text = ("> " if k == _cursor else "  ") + "%s %s" % [id, mural.textos[id]]
		var cor := Color(0.92, 0.88, 0.8)
		if linha.has(id): cor = Color(0.45, 0.42, 0.38)
		if k == _cursor: cor = Color(1, 0.9, 0.5)
		if ciclo.has(id): cor = Color(1, 0.45, 0.4)
		l.add_theme_color_override("font_color", cor)
	# Linha do tempo: os últimos LINHAS_VISIVEIS cartões.
	var de := maxi(linha.size() - LINHAS_VISIVEIS, 0)
	for i in LINHAS_VISIVEIS:
		var k := de + i
		var l := _tempo[i]
		if k >= linha.size():
			l.text = ""
			continue
		var id: String = linha[k]
		l.text = "%2d. %s %s" % [k + 1, id, mural.textos[id]]
		l.add_theme_color_override("font_color", Color(1, 0.45, 0.4) if ciclo.has(id) else Color(1, 0.9, 0.6))
