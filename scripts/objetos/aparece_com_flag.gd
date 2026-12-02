extends Node2D
## Fica visível só ENTRE duas flags: aparece quando "aparece" existir e some de vez
## quando "some" existir. Ex.: a Loira atrás do vidro da passarela (roteiro 2.1).
@export var aparece := ""
@export var some := ""


func _process(_delta: float) -> void:
	visible = (aparece == "" or Historia.tem(aparece)) and not (some != "" and Historia.tem(some))
