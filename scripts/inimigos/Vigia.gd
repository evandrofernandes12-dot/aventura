class_name Vigia
extends Capitao
## Guarda da travessia de cada época: luta como os capitães, um pouco menor.

const APELIDOS: Array[String] = ["", "Caçador da Geleira", "Quebra-Ossos", "Carrasco das Dunas", "Unidade Zero"]


func _ready() -> void:
	super()
	nome_chefe = APELIDOS[Mundo.regiao]
	vida = maxi(8, int(vida * 0.6))
	vida_max = vida
