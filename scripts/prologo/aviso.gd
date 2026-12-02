extends Control
## ABERTURA A.1 — aviso de conteúdo, antes do prólogo (texto do roteiro).
## E (ou Enter) continua para o ônibus.

const ONIBUS := "res://cenas/prologo/onibus.tscn"
const TEXTO := "The Blond é um jogo de terror psicológico sobre bullying e sobre quem assiste calado.\n\nContém humilhação em grupo, perseguição e a morte de uma personagem, que não é mostrada.\n\nÉ uma obra de ficção: a Universidade de Fortaleza aparece só como ambientação."

var _pronto := false


func _ready() -> void:
	var fundo := ColorRect.new()
	fundo.color = Color.BLACK
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fundo)
	var titulo := Label.new()
	titulo.text = "AVISO DE CONTEÚDO"
	titulo.position = Vector2(0, 70)
	titulo.size = Vector2(640, 30)
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.add_theme_font_override("font", preload("res://assets/fonts/Silkscreen-Bold.ttf"))
	titulo.add_theme_font_size_override("font_size", 16)
	titulo.add_theme_color_override("font_color", Color(0.85, 0.3, 0.3))
	add_child(titulo)
	var corpo := RichTextLabel.new()
	corpo.bbcode_enabled = true
	corpo.text = "[center]" + TEXTO + "[/center]"
	corpo.position = Vector2(90, 110)
	corpo.size = Vector2(460, 180)
	corpo.scroll_active = false
	corpo.add_theme_font_override("normal_font", preload("res://assets/fonts/fonte_dialogo.tres"))
	corpo.add_theme_font_size_override("normal_font_size", 16)
	add_child(corpo)
	var dica := Label.new()
	dica.text = "E  continuar"
	dica.position = Vector2(0, 320)
	dica.size = Vector2(640, 20)
	dica.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dica.add_theme_font_override("font", preload("res://assets/fonts/Silkscreen-Regular.ttf"))
	dica.add_theme_font_size_override("font_size", 8)
	dica.modulate = Color(1, 1, 1, 0.5)
	add_child(dica)
	modulate.a = 0.0
	var t := create_tween()
	t.tween_property(self, "modulate:a", 1.0, 1.0)
	await t.finished
	_pronto = true


func _unhandled_input(event: InputEvent) -> void:
	if _pronto and (event.is_action_pressed("interagir") or event.is_action_pressed("ui_accept")):
		_pronto = false
		Transicao.ir_para(ONIBUS)
