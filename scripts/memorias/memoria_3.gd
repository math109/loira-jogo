extends "res://scripts/fases/fase.gd"
## MEMÓRIA 3 — depois da chegada, abre a tela do e-mail. Ao enviar: F06 e o chat
## sem resposta. O SaidaDaMemoria (F06) devolve a Bia ao laboratório.


func _ready() -> void:
	super._ready()
	bia.escondida = true            # Marina está sentada: não anda, só digita
	bia.get_node("Sprite").show()
	if Dialogo.ativo:
		await Dialogo.terminou
	var tela := TelaEmail.new()
	add_child(tela)
	await tela.resolveu
	await get_tree().process_frame
	Dialogo.iniciar("res://dados/dialogos/memoria_3_fim.json")
