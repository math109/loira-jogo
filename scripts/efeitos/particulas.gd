class_name Particulas
extends CPUParticles2D
## CG 9 — PARTÍCULAS. Um nó só, com três "receitas" escolhidas no Inspector:
##   POEIRA  — pontinhos que flutuam devagar no ar parado (subsolo)
##   ALGODAO — flocos brancos que caem girando (o algodão da Marina, no banheiro)
##   CHUVA   — riscos finos que descem rápido (o ônibus usa a mesma ideia)
## Cada partícula nasce numa área (emission_rect), recebe uma velocidade e uma
## gravidade, vive "lifetime" segundos e some aos poucos (o alfa da cor diminui).

enum Tipo { POEIRA, ALGODAO, CHUVA }
@export var tipo := Tipo.POEIRA
@export var area := Vector2(320, 200)   # metade da largura e da altura da área
## A fase escurece tudo (CanvasModulate). Brilho > 1 compensa, para as partículas
## aparecerem no escuro (a mesma ideia da Marina no espelho).
@export var brilho := 4.0


func _ready() -> void:
	emission_shape = EMISSION_SHAPE_RECTANGLE
	emission_rect_extents = area
	var some := Gradient.new()                 # nasce visível e some no fim da vida
	some.set_color(0, Color(1, 1, 1, 0.0))
	some.add_point(0.2, Color(1, 1, 1, 1.0))
	some.set_color(1, Color(1, 1, 1, 0.0))
	color_ramp = some
	match tipo:
		Tipo.POEIRA:
			amount = 140
			lifetime = 6.0
			direction = Vector2(1, -0.2)
			spread = 180.0
			gravity = Vector2(0, -2)
			initial_velocity_min = 2.0
			initial_velocity_max = 8.0
			scale_amount_min = 2.0
			scale_amount_max = 3.0
			color = Color(0.95, 0.9, 0.75, 0.7)
		Tipo.ALGODAO:
			amount = 45
			lifetime = 7.0
			direction = Vector2(0.3, 1)
			spread = 30.0
			gravity = Vector2(0, 6)
			initial_velocity_min = 4.0
			initial_velocity_max = 10.0
			angular_velocity_min = -90.0
			angular_velocity_max = 90.0
			scale_amount_min = 4.0
			scale_amount_max = 7.0
			color = Color(1, 1, 1, 0.9)
		Tipo.CHUVA:
			amount = 120
			lifetime = 0.8
			direction = Vector2(0.15, 1)
			spread = 3.0
			gravity = Vector2(0, 300)
			initial_velocity_min = 220.0
			initial_velocity_max = 300.0
			scale_amount_min = 1.0
			scale_amount_max = 1.0
			color = Color(0.7, 0.8, 1, 0.5)
	modulate = Color(brilho, brilho, brilho, 1.0)
	emitting = true
