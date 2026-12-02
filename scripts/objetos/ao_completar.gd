class_name AoCompletar
extends Node
## Quando TODAS as flags de "precisa" existirem (conferido no fim de cada diálogo),
## toca o diálogo uma vez. Ex.: na guarita, depois dos três objetos, o rádio fala.
## É o mesmo jeito de pensar do SaidaDaMemoria (Aula 8), mas para qualquer cena.

@export var precisa: Array[String] = []
@export_file("*.json") var dialogo := ""

var _chave := ""


func _ready() -> void:
	_chave = "completou:%s/%s" % [owner.scene_file_path if owner else "", name]
	Dialogo.terminou.connect(_conferir)


func _conferir() -> void:
	if Historia.tem(_chave):
		return
	for flag in precisa:
		if not Historia.tem(flag):
			return
	Historia.marcar(_chave)
	await get_tree().create_timer(0.3).timeout
	Dialogo.iniciar(dialogo)
