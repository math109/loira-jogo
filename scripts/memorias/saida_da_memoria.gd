class_name SaidaDaMemoria
extends Node
## Decide QUANDO a memória acaba: só depois que todas as flags de "precisa" existirem
## (ex.: ver a porta de vidro E o poster). A ordem não importa.
## Fica como filho da cena da memória. Toda vez que um diálogo termina, ele confere.

## Flags que precisam existir para sair. Na memória 1: os fragmentos F02 e F03.
@export var precisa: Array[String] = ["fragmento:F02", "fragmento:F03"]
## Diálogo que toca quando a Bia volta para 2026.
@export_file("*.json") var dialogo_ao_voltar := ""
## O que a Marina pensa quando já viu uma das coisas, mas falta a outra (só uma vez).
@export_multiline var falta_algo := "Ainda não. Tem mais coisa para lembrar aqui."

var _avisou := false
var _saindo := false


func _ready() -> void:
	Dialogo.terminou.connect(_conferir)


func _conferir() -> void:
	if _saindo:
		return
	var vistas := 0
	for flag in precisa:
		if Historia.tem(flag):
			vistas += 1
	if vistas == precisa.size():
		_saindo = true
		Memoria.sair(dialogo_ao_voltar)
	elif vistas > 0 and not _avisou:
		_avisou = true
		Dialogo.pensar(falta_algo)
