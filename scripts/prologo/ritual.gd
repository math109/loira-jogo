extends "res://scripts/fases/fase.gd"
## PRÓLOGO 0.3 — O RITUAL. O diálogo do roteiro toca ao entrar. Enquanto Théo chama,
## a lâmpada pisca. No fim: a Marina aparece no espelho, a luz apaga, a voz responde,
## e a tela diz "Os portões do campus se trancaram." Então o Capítulo 1 começa no corredor.

const CORREDOR := "res://cenas/fases/teste_corredor.tscn"
const SOM_APAGA := preload("res://assets/audio/sfx/17_lampada_apaga.wav")
const SOM_SUSSURRO := preload("res://assets/audio/sfx/45_sussurro_loira_1.wav")

var _cor_normal: Color


func _ready() -> void:
	super._ready()
	_cor_normal = $Escuridao.color
	$MarinaNoEspelho.hide()
	_piscar()
	if Dialogo.ativo:
		await Dialogo.terminou
	await _final_do_ritual()


## A lâmpada pisca de vez em quando enquanto o diálogo acontece.
func _piscar() -> void:
	while is_inside_tree() and not _acabou:
		await get_tree().create_timer(randf_range(0.4, 1.6)).timeout
		if _acabou:
			return
		$Escuridao.color = _cor_normal * 0.35
		await get_tree().create_timer(randf_range(0.05, 0.15)).timeout
		$Escuridao.color = _cor_normal


var _acabou := false


func _final_do_ritual() -> void:
	_acabou = true
	$MarinaNoEspelho.show()                 # uma figura atrás do grupo, no reflexo
	await get_tree().create_timer(1.2).timeout
	_tocar(SOM_APAGA)
	var preto := ColorRect.new()            # a luz se apaga
	preto.color = Color.BLACK
	preto.set_anchors_preset(Control.PRESET_FULL_RECT)
	var camada := CanvasLayer.new()
	camada.layer = 4
	camada.add_child(preto)
	add_child(camada)
	await get_tree().create_timer(1.0).timeout
	_tocar(SOM_SUSSURRO)
	Dialogo.iniciar_dados({
		"personagens": {"MARINA": {"nome": "???", "cor": "#ffe6a8"}},
		"nos": {"inicio": {"quem": "MARINA", "texto": "(sussurro) Você me chamou?", "proximo": "fim"}},
	}, "inicio", "ritual")
	await Dialogo.terminou
	var aviso := Label.new()
	aviso.text = "Os portões do campus se trancaram."
	aviso.position = Vector2(0, 168)
	aviso.size = Vector2(640, 24)
	aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	aviso.add_theme_font_override("font", preload("res://assets/fonts/fonte_dialogo.tres"))
	aviso.add_theme_font_size_override("font_size", 16)
	aviso.modulate.a = 0.0
	camada.add_child(aviso)
	create_tween().tween_property(aviso, "modulate:a", 1.0, 1.2)
	await get_tree().create_timer(3.5).timeout
	Transicao.ir_para(CORREDOR)


func _tocar(som: AudioStream) -> void:
	var p := AudioStreamPlayer.new()
	p.stream = som
	p.bus = &"SFX"
	add_child(p)
	p.play()
