extends CharacterBody2D
## A LOIRA — a ameaça. Uma MÁQUINA DE ESTADOS que anda pelo Grafo da fase (GDD):
##
##   PATRULHA ──ouviu barulho──▶ INVESTIGAÇÃO ──viu a Bia──▶ CAÇA
##      ▲                                                     │
##      └──────── RECUO ◀── a Bia sumiu ou se escondeu bem ───┘
##
##   • ouvir (Comp 2): a cada meio segundo a Bia faz um barulho (bia.ruido(): correr,
##     andar, lanterna ligada). Ele se espalha pelo grafo com BFS de custo e fila de
##     prioridade, perdendo força a cada aresta. Se chega no vértice da Loira, ela
##     vai até o vértice de maior intensidade.
##   • ver (CG 2): cone de visão com produto escalar + raio sem parede no meio.
##     Com a lanterna ligada, a Bia é vista de mais longe.
##   • caçar (Comp 3): A* até a Bia, recalculado a cada 0,25 s.
##   • esconderijo (Comp 9): se a Bia se escondeu perto, a Loira vistoria com uma
##     chance que cresce com o Medo e com o tempo parada no mesmo lugar.
##   • pegar a Bia: tela de captura e volta ao último save.
##
## Ela só aparece depois que a flag "so_com_flag" existe (ex.: depois da primeira memória),
## mesmo que a flag seja marcada com a fase já aberta.

enum Estado { PATRULHA, INVESTIGACAO, CACA, RECUO }

@export var so_com_flag := "viu_memoria_1"   # vazio = aparece sempre
## Aula 9 — numa caça do roteiro (laboratório, cantina, pátio) ela já aparece caçando.
@export var comeca_cacando := false
## Aula 9 — depois desta flag ela não aparece mais nesta fase (a caça já passou).
@export var some_com_flag := ""
@export var velocidade_patrulha := 32.0
@export var velocidade_investigacao := 48.0
@export var velocidade_caca := 74.0          # a Bia anda a 70 e corre a 120: correndo, ela escapa
@export var velocidade_recuo := 40.0
@export var alcance_visao := 140.0
@export var bonus_lanterna := 70.0           # lanterna ligada: a Bia é vista de mais longe
@export var meio_angulo_visao := 55.0        # graus
@export var perda_do_ruido := 0.35           # quanto o barulho enfraquece por pixel de aresta
@export var intervalo_caca := 0.25           # A* recalculado a cada 0,25 s (GDD)

const CICLO := [1, 0, 2, 0]
const SOM_SUSSURROS := [preload("res://assets/audio/sfx/45_sussurro_loira_1.wav"), preload("res://assets/audio/sfx/46_sussurro_loira_2.wav")]
const SOM_VIU := preload("res://assets/audio/sfx/47_loira_aparicao.wav")
const SOM_PEGOU := preload("res://assets/audio/sfx/jumpScare.mp3")

var estado := Estado.PATRULHA
var direcao := Vector2.DOWN
var _grafo: Grafo
var _bia: CharacterBody2D
var _caminho: Array[Vector2] = []
var _tempo_repensar := 0.0
var _tempo_sem_ver := 0.0
var _tempo_ouvir := 0.0
var _tempo_anim := 0.0
var _ultima_vista := Vector2.ZERO
var _calma := 0.0      # depois do recuo, alguns segundos sem caçar (evita ir e voltar)
var _pegou := false
var _carencia := 2.0   # segundos no começo da fase em que ela não pode pegar a Bia

@onready var sprite: Sprite2D = $Sprite
@onready var som: AudioStreamPlayer2D = $Som
@onready var arrasto: AudioStreamPlayer2D = $Arrasto


func _ready() -> void:
	_grafo = get_parent().get_node_or_null("Grafo")
	_bia = get_parent().get_node_or_null("Bia")
	add_to_group("anda_no_grafo")
	if _bia:
		_bia.add_to_group("anda_no_grafo")
	await get_tree().physics_frame
	await get_tree().physics_frame   # o grafo já criou as arestas
	if some_com_flag != "" and Historia.tem(some_com_flag):
		queue_free()
		return
	if so_com_flag != "" and not Historia.tem(so_com_flag):
		_esperar_a_flag()
	else:
		_longe_da_bia()
		_nova_patrulha()
		if comeca_cacando:
			_mudar(Estado.CACA)


## Ainda não é a hora dela: fica invisível e parada, conferindo a flag a cada meio segundo.
func _esperar_a_flag() -> void:
	hide()
	set_physics_process(false)
	var relogio := Timer.new()
	relogio.wait_time = 0.5
	relogio.autostart = true
	relogio.timeout.connect(func():
		if Historia.tem(so_com_flag) and not Dialogo.ativo and not Memoria.ativa:
			relogio.queue_free()
			_aparecer())
	add_child(relogio)


func _aparecer() -> void:
	show()
	_carencia = 2.0
	set_physics_process(true)
	_tocar(SOM_VIU)
	Medo.subir(10.0)
	_longe_da_bia()
	_nova_patrulha()
	if comeca_cacando:
		_mudar(Estado.CACA)


func _physics_process(delta: float) -> void:
	if _grafo == null or _bia == null or _grafo.vizinhos.is_empty() or _pegou:
		return
	# Aula 9 — durante um diálogo ela espera (não é justo ser pego lendo).
	if Dialogo.ativo:
		velocity = Vector2.ZERO
		return
	if Dialogo.ativo or Memoria.ativa:
		velocity = Vector2.ZERO
		return

	_calma = maxf(_calma - delta, 0.0)
	_carencia = maxf(_carencia - delta, 0.0)
	var ve := _ve_a_bia()
	if ve:
		_ultima_vista = _bia.global_position
	_ouvir(delta)

	match estado:
		Estado.PATRULHA:
			if ve and _calma == 0.0:
				_mudar(Estado.CACA)
			elif _caminho.is_empty():
				_nova_patrulha()
		Estado.INVESTIGACAO:
			if ve:
				_mudar(Estado.CACA)
			elif _caminho.is_empty():
				_mudar(Estado.PATRULHA)            # chegou e não achou nada
		Estado.CACA:
			_tempo_sem_ver = 0.0 if ve else _tempo_sem_ver + delta
			_tempo_repensar -= delta
			if _tempo_repensar <= 0.0:
				_tempo_repensar = intervalo_caca
				_ir_ate(_bia.global_position if ve else _ultima_vista)
			if not ve and (_caminho.is_empty() or _tempo_sem_ver > 3.0):
				_perdeu_a_bia()
		Estado.RECUO:
			if _caminho.is_empty():
				_calma = 2.5
				_mudar(Estado.PATRULHA)

	_andar(delta)
	_medo_por_perto(delta)
	if _carencia == 0.0 and not _bia.escondida and global_position.distance_to(_bia.global_position) < 16.0:
		_pegar_a_bia()


# ─────────────────────────────────────────────────────────────
# SENTIDOS
# ─────────────────────────────────────────────────────────────
## CG 2 — produto escalar: a Bia está dentro do cone? + raio: tem parede no meio?
func _ve_a_bia() -> bool:
	if _bia.escondida:
		return false
	var alcance := alcance_visao
	var lanterna := get_tree().get_first_node_in_group("lanterna")
	if lanterna and lanterna.ligada:
		alcance += bonus_lanterna                 # a luz denuncia a Bia
	var ate_bia := _bia.global_position - global_position
	if ate_bia.length() > alcance:
		return false
	if ate_bia.length() > 24.0 and direcao.dot(ate_bia.normalized()) < cos(deg_to_rad(meio_angulo_visao)):
		return false
	return _livre(global_position + Vector2(0, -6), _bia.global_position + Vector2(0, -6))


## Comp 2 — o barulho da Bia anda pelo grafo (BFS com custo + heap) e perde força.
func _ouvir(delta: float) -> void:
	_tempo_ouvir -= delta
	if _tempo_ouvir > 0.0 or estado == Estado.CACA or estado == Estado.RECUO:
		return
	_tempo_ouvir = 0.5
	var forca: float = _bia.ruido()
	if forca <= 0.0:
		return
	var origem := _grafo.mais_proximo(_bia.global_position)
	var mapa: Dictionary = _grafo.propagar_ruido(origem, forca, perda_do_ruido)
	if not mapa.has(_grafo.mais_proximo(global_position)):
		return                                    # o barulho não chegou até ela
	var mais_forte := origem                      # o vértice de maior intensidade
	for v in mapa:
		if mapa[v] > mapa[mais_forte]:
			mais_forte = v
	_mudar(Estado.INVESTIGACAO)
	_ir_ate(_grafo.pontos[mais_forte])


## A Bia sumiu. Se ela está escondida ali perto, a Loira VISTORIA o esconderijo
## com uma chance (Comp 9: probabilidade). Senão, recua.
func _perdeu_a_bia() -> void:
	if _bia.escondida and global_position.distance_to(_bia.global_position) < 70.0:
		var chance := clampf(0.10 + Medo.valor / 100.0 * 0.5 + _bia.tempo_escondida * 0.04, 0.0, 0.9)
		if randf() < chance:
			_pegar_a_bia()
			return
	_mudar(Estado.RECUO)
	# recua para o vértice mais longe da Bia (BFS: o de mais saltos)
	var saltos: Dictionary = _grafo.distancias_bfs(_grafo.mais_proximo(_bia.global_position))
	var mais_longe := _grafo.mais_proximo(global_position)
	for v in saltos:
		if saltos[v] > saltos.get(mais_longe, 0):
			mais_longe = v
	_ir_ate(_grafo.pontos[mais_longe])


# ─────────────────────────────────────────────────────────────
# MOVIMENTO
# ─────────────────────────────────────────────────────────────
func _nova_patrulha() -> void:
	var aqui := _grafo.mais_proximo(global_position)
	var perto: Dictionary = _grafo.distancias_bfs(aqui, 4)
	var candidatos := []
	for v in perto:
		if perto[v] >= 2:
			candidatos.append(v)
	if candidatos.is_empty():
		return
	_caminho = _grafo.caminho_a_estrela(aqui, candidatos.pick_random())
	_puxar_caminho()


func _ir_ate(destino: Vector2) -> void:
	var de := _grafo.mais_proximo(global_position)
	var para := _grafo.mais_proximo(destino)
	_caminho = _grafo.caminho_a_estrela(de, para)
	_caminho.append(destino)   # o último trecho é direto até o destino
	_puxar_caminho()


## O A* começa no vértice mais perto dela, que pode estar ATRÁS dela.
## Para não "voltar um passo" antes de seguir, pulamos os primeiros pontos
## enquanto ela já enxerga o ponto seguinte sem parede no meio ("puxar o barbante").
func _puxar_caminho() -> void:
	while _caminho.size() >= 2 and _livre(global_position, _caminho[1]):
		_caminho.pop_front()


func _livre(de: Vector2, para: Vector2) -> bool:
	var raio := PhysicsRayQueryParameters2D.create(de, para, 1)
	raio.exclude = [get_rid(), _bia.get_rid()]
	return get_world_2d().direct_space_state.intersect_ray(raio).is_empty()


func _andar(delta: float) -> void:
	var velocidade_alvo := 0.0
	if not _caminho.is_empty():
		var alvo := _caminho[0]
		if global_position.distance_to(alvo) < 6.0:
			_caminho.pop_front()
		else:
			direcao = (alvo - global_position).normalized()
			velocidade_alvo = _velocidade()
	velocity = direcao * velocidade_alvo
	move_and_slide()
	_animar(velocidade_alvo > 0.0, delta)
	if velocidade_alvo > 0.0 and not arrasto.playing:
		arrasto.play()
	elif velocidade_alvo == 0.0:
		arrasto.stop()


func _velocidade() -> float:
	match estado:
		Estado.CACA: return velocidade_caca
		Estado.INVESTIGACAO: return velocidade_investigacao
		Estado.RECUO: return velocidade_recuo
	return velocidade_patrulha


func _animar(andando: bool, delta: float) -> void:
	var linha := 0
	if absf(direcao.x) > absf(direcao.y):
		linha = 2 if direcao.x > 0 else 1
	else:
		linha = 0 if direcao.y > 0 else 3
	var coluna := 0
	if andando:
		_tempo_anim += delta * 7.0
		coluna = CICLO[int(_tempo_anim) % CICLO.size()]
	sprite.frame = linha * 3 + coluna


func _mudar(novo: Estado) -> void:
	if novo == estado:
		return
	estado = novo
	_caminho.clear()
	_tempo_sem_ver = 0.0
	_tempo_repensar = 0.0
	if novo == Estado.CACA:
		_tocar(SOM_VIU)
		Medo.subir(15.0)
	elif novo == Estado.INVESTIGACAO and randf() < 0.6:
		_tocar(SOM_SUSSURROS.pick_random())


func _medo_por_perto(delta: float) -> void:
	var d := global_position.distance_to(_bia.global_position)
	if d < 120.0:
		Medo.subir((120.0 - d) / 120.0 * 12.0 * delta)   # quanto mais perto, mais rápido


func _tocar(stream: AudioStream) -> void:
	som.stream = stream
	som.play()


# ─────────────────────────────────────────────────────────────
# CAPTURA
# ─────────────────────────────────────────────────────────────
func _pegar_a_bia() -> void:
	_pegou = true
	velocity = Vector2.ZERO
	arrasto.stop()
	Medo.subir(100.0)
	var tela := CanvasLayer.new()
	tela.layer = 15
	tela.process_mode = Node.PROCESS_MODE_ALWAYS
	var fundo := ColorRect.new()
	fundo.color = Color(0.25, 0, 0, 0.0)
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	tela.add_child(fundo)
	var texto := Label.new()
	texto.text = "Ela te encontrou."
	texto.add_theme_font_override("font", preload("res://assets/fonts/fonte_dialogo.tres"))
	texto.add_theme_font_size_override("font_size", 24)
	texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	texto.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	texto.set_anchors_preset(Control.PRESET_FULL_RECT)
	texto.modulate.a = 0.0
	tela.add_child(texto)
	get_tree().root.add_child(tela)
	var jump := AudioStreamPlayer.new()
	jump.stream = SOM_PEGOU
	jump.bus = &"SFX"
	tela.add_child(jump)
	jump.play()
	get_tree().paused = true
	var tween := tela.create_tween()
	tween.tween_property(fundo, "color:a", 0.92, 0.4)
	tween.tween_property(texto, "modulate:a", 1.0, 0.6)
	tween.tween_interval(1.6)
	await tween.finished
	get_tree().paused = false
	tela.queue_free()
	if _bia.escondida:
		_bia.escondida = false
	# recomeça a fase atual, pela mesma porta por onde a Bia chegou
	Medo.descer(100.0)
	Transicao.recomecar_fase()


## Se a fase já começa com ela caçando (voltou de um save ou recomeçou),
## ela não pode nascer em cima da Bia: vai para o ponto do grafo mais longe dela.
func _longe_da_bia() -> void:
	if _bia == null or _grafo == null or _grafo.pontos.is_empty():
		return
	if global_position.distance_to(_bia.global_position) > 120.0:
		return
	var melhor: Vector2 = _grafo.pontos[0]
	for p in _grafo.pontos:
		if p.distance_to(_bia.global_position) > melhor.distance_to(_bia.global_position):
			melhor = p
	global_position = melhor
