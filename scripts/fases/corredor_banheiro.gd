extends "res://scripts/fases/fase.gd"
## CAPÍTULO 5 — corredor do banheiro. Na primeira vez, a memória 5 começa sozinha
## (Marina na noite do trote, do outro lado desta porta). Na volta: 5.3, o mural completo.

const MEMORIA_5 := "res://cenas/memorias/memoria_5.tscn"


func _ready() -> void:
	super._ready()
	if not Historia.tem("memoria:" + MEMORIA_5):
		await get_tree().create_timer(1.0).timeout
		Memoria.entrar(MEMORIA_5)
