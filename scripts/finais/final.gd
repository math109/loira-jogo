extends Control
## O FIM DO JOGO (Aula 8). Roteiro, "Finais" e F.4/F.5.
## A Empatia somada a noite inteira escolhe o final (Historia.final()):
##     5 a 10 → bom "Ouvida"     0 a 4 → neutro "Amanhecer"     −6 a −1 → ruim "O Ciclo"
## Depois vêm, em todos os finais: o título, o relatório "Escolhas que importaram"
## (a Empatia aparece pela primeira vez), a tela de apoio (CVV 188) e os créditos.
##
## Os textos estão em dados/finais.json, para o grupo editar sem mexer no código.

## Para testar um final sem jogar tudo: escolha aqui e rode esta cena com F6.
## "pela Empatia" = o jogo normal.
@export_enum("pela Empatia", "bom", "neutro", "ruim") var forcar_final := "pela Empatia"

const DADOS := "res://dados/finais.json"
const MENU := "res://cenas/ui/menu.tscn"
const FONTE := preload("res://assets/fonts/fonte_dialogo.tres")
const FONTE_TITULO := preload("res://assets/fonts/Silkscreen-Bold.ttf")
const FONTE_PEQUENA := preload("res://assets/fonts/Silkscreen-Regular.ttf")

## Volume de cada música de final (medido para ficar no mesmo nível das fases).
const VOLUME_MUSICA := {"bom": -7.5, "neutro": -5.5, "ruim": -7.5}

## Para o relatório: onde começa cada faixa e como ela se chama.
const FAIXAS := {"bom": "de 5 a 10, final bom", "neutro": "de 0 a 4, final neutro", "ruim": "de −6 a −1, final ruim"}

signal avancou   # o jogador apertou E/Enter numa página

var dados: Dictionary
var qual := ""
var _pagina: Control = null
var _musica: AudioStreamPlayer


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	dados = JSON.parse_string(FileAccess.get_file_as_string(DADOS))
	qual = forcar_final if forcar_final in ["bom", "neutro", "ruim"] else Historia.final()
	var f: Dictionary = dados[qual]
	Medo.descer(100.0)
	_fundo(f.fundo)
	if f.has("noite"):   # o final ruim acontece de noite: o fundo de dia fica escuro e azulado
		var noite := ColorRect.new()
		noite.color = Color(0.03, 0.04, 0.12, float(f.noite))
		noite.set_anchors_preset(Control.PRESET_FULL_RECT)
		add_child(noite)
	_musica = AudioStreamPlayer.new()
	_musica.stream = load(f.musica)
	_musica.bus = &"Music"
	_musica.volume_db = VOLUME_MUSICA.get(qual, -7.0)
	add_child(_musica)
	_musica.play()
	await get_tree().create_timer(0.8).timeout
	# 1) A cena do final, com a caixa de diálogo do jogo.
	Dialogo.iniciar_dados(_montar_dialogo(f.falas), "n0", "final " + qual)
	await Dialogo.terminou
	# 2) As páginas, uma depois da outra.
	await _mostrar(_pagina_titulo(f.titulo))
	await _mostrar(_pagina_relatorio())
	await _mostrar(_pagina_apoio())
	await _mostrar(_pagina_creditos())
	Transicao.ir_para(MENU)


## Transforma a lista [quem, texto] do JSON no mesmo formato de diálogo do jogo.
## Quem vazio = narração (aparece como pensamento, sem nome).
func _montar_dialogo(falas: Array) -> Dictionary:
	var nos := {}
	for i in falas.size():
		var quem: String = falas[i][0]
		var no := {"quem": quem if quem != "" else "NARRADOR", "texto": falas[i][1],
				"proximo": "n%d" % (i + 1) if i + 1 < falas.size() else "fim"}
		if quem == "":
			no["tipo"] = "pensamento"
		nos["n%d" % i] = no
	return {
		"personagens": {
			"NARRADOR": {"nome": ""},
			"BIA": {"nome": "Bia", "retrato": "res://assets/retratos/bia_base.jpeg", "cor": "#e8dcff"},
			"MARINA": {"nome": "Marina", "retrato": "res://assets/retratos/marina_viva_base.jpeg" if qual == "bom" else "res://assets/retratos/marina_loira_fantasma_base.jpeg", "cor": "#ffe6a8"},
			"DAVI": {"nome": "Davi", "cor": "#a8c8ff"},
		},
		"nos": nos,
	}


# ─────────────────────────────────────────────────────────────
# PÁGINAS
# ─────────────────────────────────────────────────────────────
func _mostrar(pagina: Control) -> void:
	_pagina = pagina
	pagina.modulate.a = 0.0
	add_child(pagina)
	create_tween().tween_property(pagina, "modulate:a", 1.0, 0.6)
	await get_tree().create_timer(0.6).timeout
	await avancou
	var t := create_tween()
	t.tween_property(pagina, "modulate:a", 0.0, 0.4)
	await t.finished
	pagina.queue_free()
	_pagina = null


func _unhandled_input(event: InputEvent) -> void:
	if _pagina != null and (event.is_action_pressed("interagir") or event.is_action_pressed("ui_accept")):
		get_viewport().set_input_as_handled()
		avancou.emit()


func _pagina_titulo(titulo: String) -> Control:
	var p := _pagina_preta(0.75)
	p.add_child(_texto(titulo, FONTE_TITULO, 24, Color(1, 0.95, 0.8), Vector2(0, 160), 640))
	p.add_child(_dica())
	return p


## F.4 — "Escolhas que importaram". A Empatia, escondida o jogo todo, aparece aqui.
func _pagina_relatorio() -> Control:
	var p := _pagina_preta(0.92)
	p.add_child(_texto("Escolhas que importaram", FONTE_TITULO, 16, Color(1, 0.9, 0.6), Vector2(0, 18), 640))
	p.add_child(_texto("Empatia: %d  (%s)" % [Historia.empatia, FAIXAS[qual]], FONTE, 16,
			Color(0.85, 0.82, 1.0), Vector2(0, 44), 640))
	var lista := RichTextLabel.new()
	lista.bbcode_enabled = true
	lista.position = Vector2(60, 76)
	lista.size = Vector2(520, 200)
	lista.add_theme_font_override("normal_font", FONTE)
	lista.add_theme_font_size_override("normal_font_size", 16)
	var nomes: Dictionary = dados.nomes_escolhas
	var linhas := ""
	for e in Historia.escolhas:
		var id: String = e.get("escolha", "?")
		var frase: String = e.get("relatorio", "")
		if frase == "":
			frase = e.get("opcao", "")   # escolha sem frase de relatório: mostra o que foi dito
		linhas += "[color=#c8b070]%s[/color]  %s\n" % [nomes.get(id, id), frase]
	if linhas == "":
		linhas = "[color=#888888](nenhuma escolha registrada)[/color]"
	lista.text = linhas
	p.add_child(lista)
	p.add_child(_paragrafo(dados.frase_final, Color(0.75, 0.75, 0.8), Vector2(60, 262), 520))
	p.add_child(_dica())
	return p


## F.5 — Tela de apoio.
func _pagina_apoio() -> Control:
	var p := _pagina_preta(1.0)
	var apoio: Array = dados.apoio
	p.add_child(_texto(apoio[0], FONTE_TITULO, 16, Color(1, 0.9, 0.6), Vector2(0, 84), 640))
	for i in range(1, apoio.size()):
		p.add_child(_paragrafo(apoio[i], Color.WHITE, Vector2(80, 70 + i * 72), 480))
	p.add_child(_dica())
	return p


func _pagina_creditos() -> Control:
	var p := _pagina_preta(1.0)
	var creditos: Array = dados.creditos
	p.add_child(_texto(creditos[0], FONTE_TITULO, 24, Color(1, 0.95, 0.8), Vector2(0, 60), 640))
	for i in range(1, creditos.size()):
		p.add_child(_texto(creditos[i], FONTE, 16, Color.WHITE, Vector2(0, 100 + i * 24), 640))
	p.add_child(_dica("E  voltar ao menu"))
	return p


# ─────────────────────────────────────────────────────────────
# PEÇAS
# ─────────────────────────────────────────────────────────────
func _fundo(caminho: String) -> void:
	var img := TextureRect.new()
	img.texture = load(caminho)
	img.set_anchors_preset(Control.PRESET_FULL_RECT)
	img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	img.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(img)


func _pagina_preta(opacidade: float) -> Control:
	var p := ColorRect.new()
	p.color = Color(0, 0, 0, opacidade)
	p.set_anchors_preset(Control.PRESET_FULL_RECT)
	return p


func _texto(t: String, fonte: Font, tamanho: int, cor: Color, pos: Vector2, largura: float) -> Label:
	var l := Label.new()
	l.text = t
	l.position = pos
	l.size.x = largura
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_override("font", fonte)
	l.add_theme_font_size_override("font_size", tamanho)
	l.add_theme_color_override("font_color", cor)
	return l


## Parágrafo que quebra linha (RichTextLabel mede o texto do jeito certo com a nossa fonte).
func _paragrafo(t: String, cor: Color, pos: Vector2, largura: float) -> RichTextLabel:
	var r := RichTextLabel.new()
	r.bbcode_enabled = true
	r.text = "[center]%s[/center]" % t
	r.position = pos
	r.size = Vector2(largura, 80)
	r.fit_content = true
	r.scroll_active = false
	r.add_theme_font_override("normal_font", FONTE)
	r.add_theme_font_size_override("normal_font_size", 16)
	r.add_theme_color_override("default_color", cor)
	return r


func _dica(t := "E  continuar") -> Label:
	var l := _texto(t, FONTE_PEQUENA, 8, Color(1, 1, 1, 0.45), Vector2(0, 340), 640)
	return l
