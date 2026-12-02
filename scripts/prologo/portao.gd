extends "res://scripts/fases/fase.gd"
## PRÓLOGO 0.2 — o Portão 3. A Bia desce do ônibus (a cena 0.1 é onibus.tscn).
## Tutoriais de movimento e do celular. Quando ela chega perto dos veteranos, o
## Gatilho "Trote" dispara: os veteranos CERCAM o grupo, "de forma amigável",
## e o diálogo do trote (escolha 1) começa.


func _ready() -> void:
	super._ready()
	bia.olhar_para(Vector2.DOWN)   # desce do ônibus de frente para a câmera
	$Trote.disparou.connect(_cercar)
	if Dialogo.ativo:
		await Dialogo.terminou
	Avisos.mostrar("Setas ou WASD: andar.   Shift: correr.")
	await get_tree().create_timer(3.5).timeout
	Avisos.mostrar("Tab: celular. Tem mensagens novas.")


## Os amigos chegam perto da Bia e os quatro veteranos fecham um círculo em volta.
func _cercar() -> void:
	var centro := bia.global_position
	var amigos := {"Theo": Vector2(-24, 14), "Yasmin": Vector2(24, 14), "Davi": Vector2(0, 26)}
	var cerco := [Vector2(-62, -18), Vector2(-20, -42), Vector2(26, -42), Vector2(64, -16)]
	var quadros := [6, 0, 0, 3]   # olhando para a Bia: direita, baixo, baixo, esquerda
	var t := create_tween().set_parallel()
	for nome in amigos:
		var n: Node2D = $Grupo.get_node(nome)
		t.tween_property(n, "global_position", centro + amigos[nome], 0.8)
	for i in 4:
		var v: Node2D = $Grupo.get_node("Veterano%d" % (i + 1))
		v.get_node("Sprite").frame = quadros[i]
		t.tween_property(v, "global_position", centro + cerco[i], 1.2).set_trans(Tween.TRANS_SINE)
