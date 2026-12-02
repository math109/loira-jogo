class_name Seguidor
extends Node2D
## Um amigo que acompanha a Bia (Davi, Yasmin, Théo).
## Ele guarda o caminho da Bia numa FILA de posições e anda por ela alguns passos
## atrás: entra uma posição nova no fim, sai a mais antiga da frente (FIFO).
## Assim ele contorna as mesmas paredes que a Bia contornou, sem precisar de colisão.

var atraso := 32          # quantas posições atrás da Bia ele fica
const DISTANCIA_MINIMA := 1.5

var bia: Node2D
var trilha: Array[Vector2] = []
var _sprite: Sprite2D
var _tempo := 0.0


func preparar(a_bia: Node2D, textura: Texture2D) -> void:
	bia = a_bia
	_sprite = Sprite2D.new()
	_sprite.texture = textura
	_sprite.hframes = 3
	_sprite.vframes = 4
	_sprite.offset = Vector2(0, -28)
	add_child(_sprite)
	global_position = bia.global_position + Vector2(-14, 6)
	for i in atraso:                 # começa com a fila cheia na posição dele
		trilha.append(global_position)


func _physics_process(delta: float) -> void:
	if bia == null:
		return
	# Só guarda uma posição nova quando a Bia andou (parada, ninguém se mexe).
	if bia.global_position.distance_to(trilha.back()) < DISTANCIA_MINIMA:
		_animar(Vector2.ZERO, delta)
		return
	trilha.push_back(	bia.global_position)        # entra no fim da fila
	var alvo: Vector2 = trilha.pop_front()       # sai da frente
	var movimento := alvo - global_position
	global_position = alvo
	_animar(movimento, delta)


## Linha da spritesheet pela direção (baixo, esquerda, direita, cima); coluna pelo passo.
func _animar(movimento: Vector2, delta: float) -> void:
	if movimento.length() < 0.1:
		_sprite.frame = _sprite.frame - _sprite.frame % 3   # parado: primeira coluna
		return
	var linha := 0
	if absf(movimento.x) > absf(movimento.y):
		linha = 1 if movimento.x < 0 else 2
	else:
		linha = 3 if movimento.y < 0 else 0
	_tempo += delta
	var passo := 1 + int(_tempo * 8.0) % 2
	_sprite.frame = linha * 3 + passo
