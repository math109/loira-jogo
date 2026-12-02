class_name Porta
extends Interagivel
## Uma porta (ou passagem) que leva para outra fase.
## Herda tudo do Interagivel (o "E" piscando, o "olhando para"...) e só troca
## o que acontece no interagir().
##
##   • Cena Destino:    a fase para onde vai (.tscn)
##   • Entrada Destino: o nome da Entrada lá dentro onde a Bia aparece
##   • Automatica:      passagem aberta (escada, corredor): basta andar por cima, sem E
##   • Trancada:        não abre; a Bia pensa o "Texto"

@export_file("*.tscn") var cena_destino := ""
@export var entrada_destino := ""
@export var automatica := false
@export var trancada := false
## Aula 8: a porta destranca sozinha quando esta flag existir (ex.: "mural_completo"
## na porta do banheiro: sem a história completa, a Bia não chega ao confronto).
@export var abre_com_flag := ""
## Som ao abrir. Vazio = o rangido padrão de porta (SOM_ABRIR).
@export var som_ao_abrir: AudioStream
## Som de fechar, tocado quando a Bia já está na fase nova. Vazio = SOM_FECHAR.
@export var som_ao_fechar: AudioStream
## Liga para passagens que não são porta (escada, fim de corredor): não toca nada.
@export var sem_som := false

## Sons padrão de toda porta: abrir, tentar abrir trancada e destrancar.
const SOM_ABRIR := preload("res://assets/audio/sfx/portaAbrindo.mp3")
const SOM_TRANCADA := preload("res://assets/audio/sfx/portaTrancando.mp3")
const SOM_DESTRANCOU := preload("res://assets/audio/sfx/destrancandoPorta.mp3")
const SOM_FECHAR := preload("res://assets/audio/sfx/portaFehcando.mp3")
## Quanto tempo depois de abrir a porta ela bate (a tela já clareou na fase nova).
const ATRASO_FECHAR := 0.9


func _ready() -> void:
	super._ready()   # roda o _ready do Interagivel (cria o "E")
	if automatica:
		body_entered.connect(func(corpo): if corpo.name == "Bia": interagir())


## Porta automática que destrancou enquanto a Bia já estava parada em cima dela
## (ex.: resolveu o puzzle e voltou): abre sem ela precisar sair e entrar de novo.
func _physics_process(_delta: float) -> void:
	if not (automatica and trancada and abre_com_flag != ""):
		return
	if Transicao.ocupado or Dialogo.ativo or not Historia.tem(abre_com_flag):
		return
	for corpo in get_overlapping_bodies():
		if corpo.name == "Bia":
			interagir()
			return


## Passagem automática não mostra o "E".
func _pode_interagir() -> bool:
	if automatica:
		return false
	return super._pode_interagir()


func interagir() -> void:
	if trancada and abre_com_flag != "" and Historia.tem(abre_com_flag):
		trancada = false
		Avisos.mostrar("A porta destrancou.")
		_som(SOM_DESTRANCOU)
	if trancada:
		if not automatica:   # automática trancada: a Bia só pensa (senão repetia a cada passo)
			_som(SOM_TRANCADA)   # a maçaneta não gira
		Dialogo.pensar(texto)
		return
	if cena_destino == "":
		push_warning("Porta '%s' sem Cena Destino." % name)
		return
	_som(som_ao_abrir if som_ao_abrir else SOM_ABRIR)
	_som(som_ao_fechar if som_ao_fechar else SOM_FECHAR, ATRASO_FECHAR)
	Transicao.ir_para(cena_destino, entrada_destino)


## Toca um som da porta. O player mora no autoload Transicao (que nunca é apagado e
## roda com o jogo pausado): assim o rangido continua durante o escurecimento e a
## troca de fase, em vez de ser cortado quando a fase antiga sai da árvore.
## "atraso" em segundos: o som de fechar espera a fase nova aparecer.
func _som(som: AudioStream, atraso := 0.0) -> void:
	if sem_som or Transicao.ocupado:
		return
	var p := AudioStreamPlayer.new()
	p.stream = som
	p.bus = &"SFX"
	p.volume_db = -4.0
	p.process_mode = Node.PROCESS_MODE_ALWAYS
	Transicao.add_child(p)
	p.finished.connect(p.queue_free)
	if atraso > 0.0:
		get_tree().create_timer(atraso, true).timeout.connect(p.play)   # true = conta mesmo pausado
	else:
		p.play()
