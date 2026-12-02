class_name PuzzleNoMapa
extends Interagivel
## Um objeto do mapa que abre um puzzle (balcão do catálogo, carrinho, painel...).
## No Inspector: escolha o puzzle e o que acontece quando ele é resolvido.
## Ele lembra que já foi resolvido (flag em Historia, que vai no save).

const TELAS := {
	"Catalogo": preload("res://scripts/puzzles/tela_catalogo.gd"),
	"Carrinho": preload("res://scripts/puzzles/tela_carrinho.gd"),
	"Leds": preload("res://scripts/puzzles/tela_leds.gd"),
	"Cabos": preload("res://scripts/puzzles/tela_cabos.gd"),
	"Fila": preload("res://scripts/puzzles/tela_fila.gd"),
	"Mural": preload("res://scripts/puzzles/tela_mural.gd"),
}

@export_enum("Catalogo", "Carrinho", "Leds", "Cabos", "Fila", "Mural") var puzzle := "Catalogo"
@export var flag_ao_resolver := ""          # ex.: "achou_livro_marina"
@export var fragmento := ""                 # ex.: "F05" (vai para o mural)
@export_multiline var pensamento_ao_resolver := ""
@export_multiline var depois_de_resolvido := "Já resolvi isso."
## Aula 9 — um diálogo que toca depois de resolver (ex.: o servidor mostra a conversa salva).
@export_file("*.json") var dialogo_ao_resolver := ""
## Montagem — uma memória que começa depois de resolver (ex.: o carrinho → memória 2).
@export_file("*.tscn") var memoria_ao_resolver := ""
## Montagem — só deixa abrir o puzzle depois desta flag (ex.: o carrinho depois do catálogo).
@export var precisa_flag := ""
@export_multiline var sem_a_flag := "Ainda não sei o que procurar aqui."


func _resolvido() -> bool:
	return Historia.tem(_chave + ":resolvido")


func interagir() -> void:
	if _resolvido():
		Dialogo.pensar(depois_de_resolvido)
		return
	if precisa_flag != "" and not Historia.tem(precisa_flag):
		Dialogo.pensar(sem_a_flag)
		return
	if texto != "" and not Historia.tem(_chave + ":visto"):
		Historia.marcar(_chave + ":visto")
		Dialogo.pensar(texto)
		await Dialogo.terminou
	var tela: TelaPuzzle = TELAS[puzzle].new()
	tela.resolveu.connect(_ao_resolver)
	get_tree().current_scene.add_child(tela)


func _ao_resolver() -> void:
	Historia.marcar(_chave + ":resolvido")
	if flag_ao_resolver != "":
		Historia.marcar(flag_ao_resolver)
	if fragmento != "":
		Historia.marcar("fragmento:" + fragmento)
	if pensamento_ao_resolver != "":
		Dialogo.pensar(pensamento_ao_resolver)
	if dialogo_ao_resolver != "":
		if Dialogo.ativo:
			await Dialogo.terminou
		Dialogo.iniciar(dialogo_ao_resolver)
	if memoria_ao_resolver != "":
		Memoria.entrar(memoria_ao_resolver)   # espera o pensamento acabar sozinha
