class_name TelaFila
extends TelaPuzzle
## FILA DA CANTINA — fila FIFO (Comp 7). Roteiro 4.2, cantina.
## GDD: "reconstruir a ordem em que os alunos saíram do refeitório naquela noite,
## para saber quem foi o último a ver Marina."
##
## O caderno de comandas perdeu as horas. Sobraram as anotações da moça do caixa
## (pistas). O jogador monta a FILA na ordem em que eles chegaram ao caixa: cada
## escolha entra no fim da fila (enqueue). Quando a fila fica pronta e bate com as
## pistas, o jogo atende a fila: quem está na frente sai primeiro (dequeue).
## Assim a ordem de SAÍDA aparece sozinha: é a mesma da chegada (FIFO).

const ALUNOS := ["Helena", "Paulo", "Marina", "Renato", "Carla", "Fábio"]
const PISTAS := [
	"O Paulo abriu o caixa: foi o primeiro da fila.",
	"A Carla chegou logo depois do Paulo.",
	"O Fábio entrou na fila logo atrás do Renato.",
	"A Marina estava logo atrás do Fábio. \"Vem com a gente, loirinha.\"",
	"A Helena foi a última a entrar. Sozinha.",
]

var fila: Array[String] = []   # a fila que o jogador monta: fila[0] é a frente
var _cursor := 0
var _linhas: Array[Label] = []
var _texto_fila: Label
var _atendendo := false


func _montar(p: Panel) -> void:
	dicas = ["Comece pelas pistas que dizem \"primeiro\" e \"última\".",
			"Renato, Fábio e Marina chegaram juntos, nessa ordem.",
			"Paulo, Carla, Renato, Fábio, Marina, Helena."]
	p.position = Vector2(30, 14)
	p.size = Vector2(580, 332)
	p.add_theme_stylebox_override("panel", caixa(Color(0.12, 0.11, 0.1), Color(0.6, 0.5, 0.35), 3))
	p.add_child(texto("CADERNO DE COMANDAS — QUINTA, 12/03/1998", FONTE_GRANDE, 16, Color(1, 0.85, 0.55), Vector2(0, 8), 580))
	p.add_child(texto("As horas apagaram. Monte a fila do caixa pelas anotações:", FONTE, 16, Color(0.85, 0.8, 0.7), Vector2(0, 30), 580))
	for i in PISTAS.size():
		p.add_child(texto("• " + PISTAS[i], FONTE, 16, Color(0.78, 0.72, 0.6), Vector2(24, 54 + i * 19)))
	p.add_child(texto("Alunos", FONTE_PEQUENA, 8, Color(0.7, 0.6, 0.45), Vector2(40, 156)))
	for i in ALUNOS.size():
		var l := texto("", FONTE, 16, Color.WHITE, Vector2(40, 170 + i * 20))
		p.add_child(l)
		_linhas.append(l)
	p.add_child(texto("Fila do caixa (frente → fim)", FONTE_PEQUENA, 8, Color(0.7, 0.6, 0.45), Vector2(250, 156)))
	_texto_fila = texto("", FONTE, 16, Color(1, 0.9, 0.6), Vector2(250, 170))
	_texto_fila.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_texto_fila.size.x = 310
	p.add_child(_texto_fila)
	p.add_child(texto("^ v aluno   E entra na fila   < tira o último   H dica   ESC sair", FONTE_PEQUENA, 8, Color(0.6, 0.55, 0.45), Vector2(0, 314), 580))
	_atualizar()


func _tecla(event: InputEvent) -> void:
	if _atendendo:
		return
	var d := direcao(event)
	if d.y != 0:
		_cursor = posmod(_cursor + d.y, ALUNOS.size())
	elif d.x < 0:
		if not fila.is_empty():
			fila.pop_back()          # desfaz a última escolha
	elif confirmou(event):
		var nome: String = ALUNOS[_cursor]
		if fila.has(nome):
			return
		fila.push_back(nome)         # ENQUEUE: entra no fim da fila
		if fila.size() == ALUNOS.size():
			_conferir()
	else:
		return
	tocar(SOM_MOVER)
	_atualizar()


## Confere a fila montada com cada pista.
func _conferir() -> void:
	var pos := {}
	for i in fila.size():
		pos[fila[i]] = i
	var ok: bool = pos["Paulo"] == 0 \
			and pos["Carla"] == pos["Paulo"] + 1 \
			and pos["Fábio"] == pos["Renato"] + 1 \
			and pos["Marina"] == pos["Fábio"] + 1 \
			and pos["Helena"] == fila.size() - 1
	if not ok:
		errar("Essa fila não bate com as anotações.")
		fila.clear()
		return
	_atender()


## A fila está certa: o caixa atende. DEQUEUE um por um: quem está na frente sai.
func _atender() -> void:
	_atendendo = true
	var saida: Array[String] = []
	var atendimento := fila.duplicate()
	while not atendimento.is_empty():
		saida.append(atendimento.pop_front())   # pop_front = sai quem está na frente
		_texto_fila.text = "Saíram pela catraca:\n" + " → ".join(saida)
		tocar(SOM_MOVER)
		await get_tree().create_timer(0.35).timeout
	resolver("Marina saiu com a Turma do Fundo. Helena foi atrás, sozinha.")


func _atualizar() -> void:
	for i in ALUNOS.size():
		var nome: String = ALUNOS[i]
		var na_fila := fila.has(nome)
		_linhas[i].text = ("> " if i == _cursor else "  ") + nome
		_linhas[i].add_theme_color_override("font_color",
				Color(0.45, 0.42, 0.38) if na_fila else (Color(1, 0.9, 0.5) if i == _cursor else Color(0.9, 0.88, 0.82)))
	var t := ""
	for i in fila.size():
		t += "%d. %s\n" % [i + 1, fila[i]]
	_texto_fila.text = t
