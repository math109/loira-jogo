class_name GradeComCadeado
extends Interagivel
## A grade com cadeado de 4 números (porta da escada).
## Trancada: E abre a TelaCadeado. Aberta: vira passagem para "cena_destino".
## Quando a fase do outro lado ainda não existe, a Bia só comenta.

@export var senha := "0859"
@export_file("*.tscn") var cena_destino := ""
@export var entrada_destino := ""

const SOM_CADEADO := preload("res://assets/audio/sfx/padlock.mp3")
const SOM_GRADE := preload("res://assets/audio/sfx/abrindoPorta.mp3")


func _aberta() -> bool:
	return Historia.tem(_chave + ":aberta")


func interagir() -> void:
	if _aberta():
		_passar()
		return
	if texto != "" and not Historia.tem(_chave + ":vista"):
		Historia.marcar(_chave + ":vista")
		Dialogo.pensar(texto)
		await Dialogo.terminou
	var tela := TelaCadeado.new()
	tela.senha = senha
	tela.resolveu.connect(_ao_abrir)
	get_tree().current_scene.add_child(tela)


func _ao_abrir() -> void:
	Historia.marcar(_chave + ":aberta")
	Avisos.mostrar("O cadeado abriu.")
	_tocar(SOM_CADEADO)
	# Montagem: a Bia comenta e o rádio do Seu Raimundo indica o caminho (roteiro 1.5).
	Dialogo.iniciar("res://dados/dialogos/cap1_cadeado_aberto.json")


func _passar() -> void:
	if cena_destino == "":
		Dialogo.pensar("A grade está aberta. A escada desce para o escuro.")
		return
	# O rangido da grade toca no autoload Transicao para não ser cortado na troca de fase.
	var p := AudioStreamPlayer.new()
	p.stream = SOM_GRADE
	p.bus = &"SFX"
	p.volume_db = -4.0
	p.process_mode = Node.PROCESS_MODE_ALWAYS
	Transicao.add_child(p)
	p.finished.connect(p.queue_free)
	p.play()
	Transicao.ir_para(cena_destino, entrada_destino)
