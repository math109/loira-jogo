extends "res://scripts/fases/fase.gd"
## MEMÓRIA 5 — BATER NA PORTA (roteiro 5.2). A única ação é bater (E).
## 1 levada · 2 a fechadura gira (F12) · 3 "Alguém aí?" · 4 "Por favor", uma sombra
## passa e hesita (F15) · 5 "Abre a porta", "é só trote" no rádio (F13) · 6 silêncio,
## a cantiga (F16) · a tela escurece · a manhã, a porta aberta (F17).
## Não mostra a morte nem o corpo: corta no silêncio.

const BATIDA := preload("res://assets/audio/sfx/53_batida_unica.wav")
const CHAVE := preload("res://assets/audio/sfx/17_lampada_apaga.wav")
const RADIO := preload("res://assets/audio/sfx/56_radio_chiado.wav")

const PEDIDOS := [
	{"fala": "Alguém aí?", "frag": ""},
	{"fala": "Alguém? Por favor.", "frag": "F15"},
	{"fala": "Abre a porta.", "frag": "F13"},
]

var _batidas := 0
var _esperando := false


func _ready() -> void:
	super._ready()
	bia.escondida = true            # só bater: não anda
	bia.get_node("Sprite").show()
	bia.olhar_para(Vector2.DOWN)
	$Sombra.hide()
	if Dialogo.ativo:
		await Dialogo.terminou
	_tocar(CHAVE)                   # a fechadura gira do lado de fora
	Historia.marcar("fragmento:F12")
	await _fala("NARRADOR", "As risadas se afastam. A fechadura gira do lado de fora.")
	_esperar_batida()


func _esperar_batida() -> void:
	_esperando = true
	Avisos.mostrar("E: bater na porta")


func _unhandled_input(event: InputEvent) -> void:
	if _esperando and event.is_action_pressed("interagir") and not Dialogo.ativo:
		get_viewport().set_input_as_handled()
		_esperando = false
		_bater()


func _bater() -> void:
	_tocar(BATIDA)
	var pedido: Dictionary = PEDIDOS[_batidas]
	_batidas += 1
	await _fala("MARINA", pedido.fala)
	if pedido.frag == "F15":         # passos do outro lado; uma sombra hesita e segue
		$Sombra.show()
		var t := create_tween()
		t.tween_property($Sombra, "position:x", 104.0, 1.2)
		t.tween_interval(1.0)        # hesita
		t.tween_property($Sombra, "position:x", 220.0, 1.0)
		await t.finished
		$Sombra.hide()
		await _fala("NARRADOR", "Passos passam do outro lado. Uma sombra para na porta, hesita... e segue.")
	elif pedido.frag == "F13":
		_tocar(RADIO)
		await _fala("VOZ", "(pelo rádio, distorcida) Relaxa. É só trote.")
	if pedido.frag != "":
		Historia.marcar("fragmento:" + pedido.frag)
	if _batidas < 3:
		_esperar_batida()
		return
	# 6. Silêncio. A cantiga. Corta.
	await _fala("NARRADOR", "Marina senta no chão e canta baixinho.")
	await _fala("MARINA", "Uma vez eu chamei, duas vezes eu pedi, três vezes eu esperei... e ninguém, ninguém, ninguém.")
	await _fala("MARINA", "(quase sem voz) Eu chamei. Três vezes. Eu chamei.")
	Historia.marcar("fragmento:F16")
	var t := create_tween()
	t.tween_property($Escuridao, "color", Color.BLACK, 2.5)
	await t.finished
	await get_tree().create_timer(1.5).timeout
	await _fala("NARRADOR", "Na manhã seguinte, a porta é aberta. O caso é registrado como acidente.")
	Historia.marcar("fragmento:F17")
	Memoria.sair("res://dados/dialogos/memoria_5_volta.json")


func _fala(quem: String, texto: String) -> void:
	var no := {"quem": quem, "texto": texto, "proximo": "fim"}
	if quem == "NARRADOR":
		no["tipo"] = "pensamento"
	Dialogo.iniciar_dados({
		"personagens": {
			"NARRADOR": {"nome": ""},
			"MARINA": {"nome": "Marina", "retrato": "res://assets/retratos/marina_viva_base.jpeg", "cor": "#ffe6a8"},
			"VOZ": {"nome": "Rádio", "cor": "#9a9a9a"},
		},
		"nos": {"inicio": no},
	}, "inicio", "memoria5")
	await Dialogo.terminou


func _tocar(som: AudioStream) -> void:
	var p := AudioStreamPlayer.new()
	p.stream = som
	p.bus = &"SFX"
	add_child(p)
	p.play()
