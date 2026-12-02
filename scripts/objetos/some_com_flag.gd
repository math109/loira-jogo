extends Node2D
## Some da fase quando a flag existir (ex.: o Davi encolhido na sala some quando
## passa a seguir a Bia; quem anda com ela agora é o Seguidor).
@export var flag := ""


func _process(_delta: float) -> void:
	if flag != "" and Historia.tem(flag):
		queue_free()
