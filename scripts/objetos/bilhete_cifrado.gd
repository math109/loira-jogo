class_name BilheteCifrado
extends Interagivel
## O bilhete ao lado da grade: abre a TelaBilhete (Cifra de César).
## Na primeira vez a Bia comenta; quando decifra, a senha vai para as Notas do celular.

const FLAG := "bilhete_escada_decifrado"


func interagir() -> void:
	if not Historia.tem("viu:" + FLAG):
		Historia.marcar("viu:" + FLAG)
		if Historia.tem("seguindo:davi"):   # Montagem: com o Davi junto, ele dá a pista (roteiro 1.5)
			Dialogo.iniciar_dados({"personagens": {"DAVI": {"nome": "Davi", "cor": "#a8c8ff"}},
					"nos": {"inicio": {"quem": "DAVI", "texto": "Tem um padrão aqui. Soma, resto de 26.", "proximo": "fim"}}},
					"inicio", "davi_cifra")
		else:
			Dialogo.pensar("As letras estão trocadas. Se cada letra andou algumas casas no alfabeto, dá para andar de volta.")
		await Dialogo.terminou
	var tela := TelaBilhete.new()
	tela.decifrou.connect(_ao_decifrar)
	get_tree().current_scene.add_child(tela)


func _ao_decifrar() -> void:
	if Historia.tem(FLAG):
		return
	Historia.marcar(FLAG)
	Celular.anotar("Bilhete da escada (chave 3): TRES VEZES. ZERO OITO CINCO NOVE.")
