extends CanvasLayer
## TRANSIÇÃO — autoload. Troca de fase com a tela escurecendo e clareando.
##
##   Transicao.ir_para("res://cenas/fases/sala_professores.tscn", "porta")
##
## O segundo valor é o nome da ENTRADA (um nó dentro de "Entradas" na fase nova)
## onde a Bia vai aparecer. A fase lê Transicao.entrada no _ready (fase.gd).

const DURACAO := 0.35   # segundos para escurecer (e o mesmo para clarear)

var entrada := ""       # onde a Bia aparece na próxima fase
var ultima_entrada := ""   # a porta por onde a Bia entrou na fase atual (para recomeçar a fase)
var _foto := {}            # como a história estava quando a Bia entrou na fase atual
# Aula 5 Parte 2 — ao carregar um save, a Bia volta para o ponto exato onde salvou.
var posicao := Vector2.INF   # INF = "não usar" (vale a entrada)
var olhando := Vector2.DOWN
var ocupado := false    # já está trocando? (evita trocar duas vezes)

var _tela: ColorRect


func _ready() -> void:
	layer = 20                                 # por cima de tudo, até do celular
	process_mode = Node.PROCESS_MODE_ALWAYS    # funciona com o jogo pausado

	_tela = ColorRect.new()
	_tela.color = Color.BLACK
	_tela.modulate.a = 0.0                     # começa transparente
	_tela.set_anchors_preset(Control.PRESET_FULL_RECT)
	_tela.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_tela)


func ir_para(cena: String, nome_entrada := "") -> void:
	if ocupado:
		return
	ocupado = true
	entrada = nome_entrada
	ultima_entrada = nome_entrada
	_tirar_foto()
	get_tree().paused = true        # ninguém anda nem gasta bateria no escuro

	await _escurecer(1.0)           # 1) tela preta
	get_tree().change_scene_to_file(cena)   # 2) troca a fase
	await get_tree().scene_changed  # espera a fase nova estar na árvore
	get_tree().paused = false
	await _escurecer(0.0)           # 3) clareia
	ocupado = false


## Tween: anima a transparência da tela preta até "alvo" (0 = some, 1 = preta).
func _escurecer(alvo: float) -> void:
	var tween := create_tween()
	tween.tween_property(_tela, "modulate:a", alvo, DURACAO)
	await tween.finished
	
## Guarda como a história estava ao entrar na fase (para recomeçar a fase se a Loira pegar).
func _tirar_foto() -> void:
	_foto = {
		"empatia": Historia.empatia,
		"flags": Historia.flags.duplicate(true),
		"escolhas": Historia.escolhas.duplicate(true),
		"inventario": Inventory.to_dict(),
	}

## A Loira pegou: desfaz o que aconteceu nesta fase e recomeça pela mesma porta.
func recomecar_fase() -> void:
	if ocupado:
		return
	if not _foto.is_empty():
		Historia.empatia = _foto["empatia"]
		Historia.flags = _foto["flags"].duplicate(true)
		Historia.escolhas.assign(_foto["escolhas"].duplicate(true))
		Inventory.from_dict(_foto["inventario"])
	ir_para(get_tree().current_scene.scene_file_path, ultima_entrada)
