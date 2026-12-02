extends Control
## Cena de TESTE: abre qualquer puzzle sem precisar andar até ele.
## Abra cenas/testes/teste_puzzles.tscn e aperte F6. Setas escolhem, E abre.

const PUZZLES := [
	["Cifra de César (bilhete)", preload("res://scripts/puzzles/tela_bilhete.gd")],
	["Cadeado 0859", preload("res://scripts/puzzles/tela_cadeado.gd")],
	["Catálogo — tabela hash", preload("res://scripts/puzzles/tela_catalogo.gd")],
	["Carrinho — pilha", preload("res://scripts/puzzles/tela_carrinho.gd")],
	["Painel de LEDs — binário", preload("res://scripts/puzzles/tela_leds.gd")],
	["Rede de cabos — grafo + BFS", preload("res://scripts/puzzles/tela_cabos.gd")],
	["Fila da cantina — FIFO", preload("res://scripts/puzzles/tela_fila.gd")],
	["Mural — só os cartões encontrados", preload("res://scripts/puzzles/tela_mural.gd")],
	["Mural — com os 20 cartões (teste)", preload("res://scripts/puzzles/tela_mural.gd")],
]

var _cursor := 0
var _linhas: Array[Label] = []
var _aberta: Node = null


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var fundo := ColorRect.new()
	fundo.color = Color(0.05, 0.05, 0.08)
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fundo)
	var fonte := load("res://assets/fonts/fonte_dialogo.tres")
	for i in PUZZLES.size():
		var l := Label.new()
		l.position = Vector2(180, 60 + i * 30)
		l.add_theme_font_override("font", fonte)
		l.add_theme_font_size_override("font_size", 16)
		add_child(l)
		_linhas.append(l)
	_atualizar()


func _unhandled_input(event: InputEvent) -> void:
	if _aberta != null:
		return
	if event.is_action_pressed("ui_down"):
		_cursor = posmod(_cursor + 1, PUZZLES.size())
	elif event.is_action_pressed("ui_up"):
		_cursor = posmod(_cursor - 1, PUZZLES.size())
	elif event.is_action_pressed("interagir") or event.is_action_pressed("ui_accept"):
		_abrir()
		return
	_atualizar()


func _abrir() -> void:
	if PUZZLES[_cursor][0].contains("20 cartões"):
		for i in range(1, 21):           # finge que a Bia já achou todos
			Historia.marcar("fragmento:F%02d" % i)
	var tela: TelaPuzzle = PUZZLES[_cursor][1].new()
	if tela is TelaCadeado:
		tela.senha = "0859"
	var nome: String = PUZZLES[_cursor][0]
	tela.resolveu.connect(func(): Avisos.mostrar("Resolvido: " + nome))
	tela.fechou.connect(func(): _aberta = null)
	_aberta = tela
	add_child(tela)


func _atualizar() -> void:
	for i in PUZZLES.size():
		_linhas[i].text = ("> " if i == _cursor else "  ") + PUZZLES[i][0]
		_linhas[i].modulate = Color(1, 0.9, 0.5) if i == _cursor else Color(0.8, 0.8, 0.85)
