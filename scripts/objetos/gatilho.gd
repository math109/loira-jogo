class_name Gatilho
extends Area2D
## GATILHO: quando a Bia entra nesta área, começa um diálogo (só uma vez).
## Se "cena_depois" estiver preenchida, quando o diálogo acabar o jogo muda de cena.
## Serve para cenas de história: chegar perto dos veteranos, entrar numa sala...

@export_file("*.json") var dialogo := ""
@export_file("*.tscn") var cena_depois := ""
@export var entrada_depois := ""
## Só dispara se esta flag existir (vazio = sempre).
@export var precisa_flag := ""

signal disparou   # avisa a fase (ex.: os veteranos cercam o grupo)

var _chave := ""


func _ready() -> void:
	_chave = "gatilho:%s/%s" % [owner.scene_file_path if owner else "", get_path()]
	body_entered.connect(_ao_entrar)


func _ao_entrar(corpo: Node) -> void:
	if corpo.name != "Bia" or Historia.tem(_chave):
		return
	if precisa_flag != "" and not Historia.tem(precisa_flag):
		return
	Historia.marcar(_chave)
	disparou.emit()
	if dialogo != "":
		Dialogo.iniciar(dialogo)
		await Dialogo.terminou
	if cena_depois != "":
		Transicao.ir_para(cena_depois, entrada_depois)
