class_name InteragivelCondicional
extends Interagivel
## Um interagível que só "funciona" quando todas as flags de "precisa" existem.
## Funcionando: toca o diálogo (Dialogo Ok) ou pensa o texto (Texto Ok) e marca a flag
## "Marca Flag" (ex.: um fragmento). Sem as flags: pensa "Texto Sem".
## Ex.: os objetos da guarita (F14, F18, F20), as coisas da bandeja na memória 4.

@export var precisa: Array[String] = []
@export_file("*.json") var dialogo_ok := ""
@export_multiline var texto_ok := ""
@export var marca_flag := ""
@export_multiline var texto_sem := ""


func interagir() -> void:
	for flag in precisa:
		if not Historia.tem(flag):
			if texto_sem != "":
				Dialogo.pensar(texto_sem)
			return
	if marca_flag != "" and Historia.tem(marca_flag):
		Dialogo.pensar(texto_ok if texto_ok != "" else texto)
		return
	if marca_flag != "":
		Historia.marcar(marca_flag)
	if dialogo_ok != "":
		Dialogo.iniciar(dialogo_ok)
	elif texto_ok != "":
		Dialogo.pensar(texto_ok)
