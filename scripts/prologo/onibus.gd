extends Control
## PRÓLOGO 0.1 — DENTRO DO ÔNIBUS. Uma tela de diálogo (o plano permite): o vidro
## embaçado da janela, a chuva escorrendo (partículas, CG 9), as luzes da rua passando,
## e o som do ônibus e da chuva. No fim, o ônibus para e o jogo vai para o portão.

const PORTAO := "res://cenas/prologo/portao.tscn"


func _ready() -> void:
	var fundo := ColorRect.new()                 # o interior escuro
	fundo.color = Color(0.05, 0.06, 0.09)
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fundo)
	for i in 3:                                  # três janelas
		var janela := ColorRect.new()
		janela.color = Color(0.16, 0.2, 0.28)
		janela.position = Vector2(40 + i * 200, 40)
		janela.size = Vector2(160, 150)
		add_child(janela)
		_luzes_da_rua(janela)
		_chuva(janela)
		var embacado := ColorRect.new()          # o vidro embaçado por cima
		embacado.color = Color(0.7, 0.75, 0.8, 0.18)
		embacado.set_anchors_preset(Control.PRESET_FULL_RECT)
		janela.add_child(embacado)
	_som("res://assets/audio/ambiente/onibus.mp3", -6.0)
	_som("res://assets/audio/ambiente/22_chuva_leve.wav", -10.0)
	await get_tree().create_timer(1.0).timeout
	Dialogo.iniciar("res://dados/dialogos/prologo_onibus.json")
	await Dialogo.terminou
	Transicao.ir_para(PORTAO)


## Gotas que escorrem pelo vidro: um CPUParticles2D por janela.
func _chuva(janela: Control) -> void:
	var p := CPUParticles2D.new()
	p.position = Vector2(80, -4)
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(80, 2)
	p.amount = 40
	p.lifetime = 2.5
	p.direction = Vector2(0.15, 1)
	p.spread = 4.0
	p.gravity = Vector2(0, 40)
	p.initial_velocity_min = 10.0
	p.initial_velocity_max = 30.0
	p.scale_amount_min = 0.8
	p.scale_amount_max = 1.4
	p.color = Color(0.75, 0.82, 0.95, 0.55)
	p.texture = _textura_gota()
	janela.clip_contents = true
	janela.add_child(p)


## Luzes amareladas da rua passando pela janela, da direita para a esquerda.
func _luzes_da_rua(janela: Control) -> void:
	var luz := ColorRect.new()
	luz.color = Color(1, 0.8, 0.45, 0.35)
	luz.size = Vector2(14, 150)
	luz.position = Vector2(170, 0)
	janela.add_child(luz)
	var t := create_tween().set_loops()
	t.tween_property(luz, "position:x", -20.0, 1.6 + randf())
	t.tween_property(luz, "position:x", 170.0, 0.0)
	t.tween_interval(randf_range(0.6, 2.0))


func _som(caminho: String, volume: float) -> void:
	var s := AudioStreamPlayer.new()
	s.stream = load(caminho)
	s.volume_db = volume
	s.bus = &"SFX"
	add_child(s)
	s.play()
	s.finished.connect(s.play)


## Uma gota é um risquinho de 1 x 7 pixels, mais forte embaixo (feito em código).
func _textura_gota() -> Texture2D:
	var img := Image.create(1, 7, false, Image.FORMAT_RGBA8)
	for y in 7:
		img.set_pixel(0, y, Color(1, 1, 1, float(y + 1) / 7.0))
	return ImageTexture.create_from_image(img)
