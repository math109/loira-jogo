class_name Cifra
## CIFRA DE CÉSAR — Comp 9 do GDD (aritmética modular).
##
## Cada letra anda "chave" casas no alfabeto. Depois do Z volta para o A,
## e é isso que o "resto da divisão por 26" faz:
##     cifrar:    nova = (letra + chave) mod 26
##     decifrar:  letra = (nova − chave) mod 26
## Exemplo com chave 3:  T(19) + 3 = 22 = W     Z(25) + 3 = 28 mod 26 = 2 = C
##
## Só mexe em A..Z. Espaços, números e pontuação passam do jeito que estão.

const ALFABETO := 26


static func cifrar(texto: String, chave: int) -> String:
	return _andar(texto, chave)


static func decifrar(texto: String, chave: int) -> String:
	return _andar(texto, -chave)   # decifrar é andar para trás


static func _andar(texto: String, casas: int) -> String:
	var resultado := ""
	for letra in texto.to_upper():
		var codigo := letra.unicode_at(0)
		if codigo < 65 or codigo > 90:      # não é letra de A (65) a Z (90)
			resultado += letra
			continue
		var posicao := codigo - 65           # A = 0, B = 1, ..., Z = 25
		# posmod e não %: em GDScript, -1 % 26 dá -1, e posmod(-1, 26) dá 25.
		# Assim "A" andando 3 para trás vira "X", como deve ser.
		var nova := posmod(posicao + casas, ALFABETO)
		resultado += char(65 + nova)
	return resultado
