class_name TelaPuzzle
extends CanvasLayer
## Base das telas de puzzle (bilhete, cadeado...). Cuida do que é igual em todas:
##   • pausa o jogo enquanto está aberta (a Loira e o Medo param)
##   • escurece o fundo e monta um painel no meio da tela
##   • Esc fecha, e o sinal "fechou" avisa quem abriu
## Cada puzzle só implementa _montar(painel) e _tecla(event).

signal fechou
signal resolveu   # o puzzle foi resolvido (quem abriu decide o que acontece)

const FONTE := preload("res://assets/fonts/fonte_dialogo.tres")
const FONTE_PEQUENA := preload("res://assets/fonts/Silkscreen-Regular.ttf")
const FONTE_GRANDE := preload("res://assets/fonts/Silkscreen-Bold.ttf")
const SOM_MOVER := preload("res://assets/audio/sfx/30_menu_mover.wav")
const SOM_CERTO := preload("res://assets/audio/sfx/38_mural_valido.wav")
const SOM_ERRADO := preload("res://assets/audio/sfx/39_mural_invalido.wav")
const SOM_FECHAR := preload("res://assets/audio/sfx/32_menu_voltar.wav")

var painel: Panel
## Dicas do puzzle, da mais leve para a mais direta (tecla H). Cada puzzle preenche no _montar.
var dicas: Array[String] = []
var _dica_atual := -1
var _caixa_dica: Panel
var _som: AudioStreamPlayer
var _pausado_antes := false


func _ready() -> void:
	layer = 6                                  # acima do HUD, abaixo do celular (7)
	process_mode = Node.PROCESS_MODE_ALWAYS    # funciona com o jogo pausado
	_pausado_antes = get_tree().paused
	get_tree().paused = true
	_som = AudioStreamPlayer.new()
	_som.bus = &"SFX"
	add_child(_som)
	var escurecer := ColorRect.new()
	escurecer.color = Color(0, 0, 0, 0.7)
	escurecer.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(escurecer)
	painel = Panel.new()
	add_child(painel)
	_montar(painel)


func _input(event: InputEvent) -> void:
	if event.is_echo() and not (event.is_action("ui_up") or event.is_action("ui_down")):
		return
	if event.is_action_pressed("ui_cancel"):
		tocar(SOM_FECHAR)
		fechar()
	elif event is InputEventKey and event.pressed and event.keycode == KEY_H:
		mostrar_dica()
	else:
		if _caixa_dica != null and event.is_pressed():
			_caixa_dica.hide()           # qualquer outra tecla esconde a dica
		_tecla(event)
	get_viewport().set_input_as_handled()      # nenhuma tecla vaza para o jogo


func fechar() -> void:
	get_tree().paused = _pausado_antes
	fechou.emit()
	queue_free()


func tocar(som: AudioStream) -> void:
	# O som toca na fase, para não ser cortado quando a tela fecha.
	var p := AudioStreamPlayer.new()
	p.stream = som
	p.bus = &"SFX"
	p.process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().root.add_child(p)
	p.play()
	p.finished.connect(p.queue_free)


## Atalho para criar textos.
func texto(t: String, fonte: Font, tamanho: int, cor: Color, pos: Vector2, largura := 0.0) -> Label:
	var l := Label.new()
	l.text = t
	l.position = pos
	l.add_theme_font_override("font", fonte)
	l.add_theme_font_size_override("font_size", tamanho)
	l.add_theme_color_override("font_color", cor)
	if largura > 0.0:
		l.size.x = largura
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l


func caixa(fundo: Color, borda: Color, largura := 2) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fundo
	s.border_color = borda
	s.set_border_width_all(largura)
	return s


## H: mostra a próxima dica (a primeira é leve, a última quase entrega a resposta).
## Cada dica vista sobe um pouco o Medo: pedir ajuda tem um custo pequeno.
func mostrar_dica() -> void:
	if dicas.is_empty():
		return
	_dica_atual = mini(_dica_atual + 1, dicas.size() - 1)
	if _caixa_dica == null:
		_caixa_dica = Panel.new()
		_caixa_dica.position = Vector2(40, 296)
		_caixa_dica.size = Vector2(560, 56)
		_caixa_dica.add_theme_stylebox_override("panel", caixa(Color(0.04, 0.04, 0.07, 0.97), Color(0.85, 0.82, 1.0), 1))
		var l := RichTextLabel.new()
		l.name = "Texto"
		l.bbcode_enabled = true
		l.position = Vector2(10, 6)
		l.size = Vector2(540, 46)
		l.scroll_active = false
		l.add_theme_font_override("normal_font", FONTE)
		l.add_theme_font_size_override("normal_font_size", 16)
		_caixa_dica.add_child(l)
		add_child(_caixa_dica)
	_caixa_dica.show()
	var l: RichTextLabel = _caixa_dica.get_node("Texto")
	l.text = "[color=#c8b070]Dica %d/%d:[/color] %s" % [_dica_atual + 1, dicas.size(), dicas[_dica_atual]]
	tocar(SOM_MOVER)
	Medo.subir(1.0)


## Chamado pelo puzzle quando o jogador acerta: toca o som, mostra a mensagem
## por um instante e fecha a tela.
func resolver(mensagem := "") -> void:
	set_process_input(false)                   # nada de teclas durante o "acertou"
	tocar(SOM_CERTO)
	if mensagem != "":
		var aviso := texto(mensagem, FONTE, 16, Color(1, 0.9, 0.5), Vector2(0, painel.size.y - 40), painel.size.x)
		painel.add_child(aviso)
	await get_tree().create_timer(1.4, true, false, true).timeout
	resolveu.emit()
	fechar()


func errar(mensagem := "") -> void:
	tocar(SOM_ERRADO)
	Medo.subir(3.0)
	if mensagem != "":
		Avisos.mostrar(mensagem)
	var x := painel.position.x
	var t := create_tween()
	for dx in [6, -6, 4, -4, 0]:
		t.tween_property(painel, "position:x", x + dx, 0.04)


## Caixinha com texto dentro (para livros, nós, LEDs...).
func bloco(t: String, pos: Vector2, tam: Vector2, fundo: Color, borda: Color, cor_texto := Color.WHITE) -> Panel:
	var b := Panel.new()
	b.position = pos
	b.size = tam
	b.add_theme_stylebox_override("panel", caixa(fundo, borda, 1))
	var l := texto(t, FONTE, 16, cor_texto, Vector2(0, (tam.y - 20) / 2.0), tam.x)
	l.name = "Texto"
	b.add_child(l)
	return b


## Setas (ou WASD) viram uma direção: (−1,0) esquerda, (1,0) direita, (0,−1) cima, (0,1) baixo.
func direcao(event: InputEvent) -> Vector2i:
	if event.is_action_pressed("ui_left") or event.is_action_pressed("mover_esquerda"): return Vector2i.LEFT
	if event.is_action_pressed("ui_right") or event.is_action_pressed("mover_direita"): return Vector2i.RIGHT
	if event.is_action_pressed("ui_up") or event.is_action_pressed("mover_cima"): return Vector2i.UP
	if event.is_action_pressed("ui_down") or event.is_action_pressed("mover_baixo"): return Vector2i.DOWN
	return Vector2i.ZERO


func confirmou(event: InputEvent) -> bool:
	return event.is_action_pressed("interagir") or event.is_action_pressed("ui_accept")


# Para os filhos sobrescreverem
func _montar(_p: Panel) -> void:
	pass


func _tecla(_event: InputEvent) -> void:
	pass
