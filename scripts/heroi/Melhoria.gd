class_name Melhoria
extends RefCounted
## Coleta e melhorias: Lascas do Tempo e Engrenagens Douradas viram armadura, arma e golpes melhores. Fica tudo no progresso.

const MAX: int = 5
const LASCAS: Array[int] = [15, 30, 50, 75, 100]
const ENGRENAGENS: Array[int] = [0, 1, 2, 2, 3]
const TIPOS: Array[String] = ["armadura", "arma", "golpes"]
const TOM: Array[Color] = [Color(0.8, 0.5, 0.28), Color(0.82, 0.87, 0.95), Color(1.0, 0.78, 0.3), Color(0.35, 0.9, 1.0), Color(0.86, 0.5, 1.0)] # bronze, prata, ouro, cristal, tempo
const METAL: Array[String] = ["Bronze", "Prata", "Ouro", "Cristal", "Tempo"]
const GOLPES: Array = [
	["Giro do Tempo", "Role e aperte ATACAR: acerta todo mundo em volta."],
	["Fenda Profunda", "O golpe no chão fica bem maior e mais forte."],
	["Mestre do Especial", "O botão roxo fica mais forte e volta mais rápido."],
	["Onda do Tempo", "O último golpe da sequência solta uma onda que atravessa."],
	["Escudo Trovão", "Defender na hora certa derruba quem está em volta."],
]


static func nivel(tipo: String) -> int:
	return clampi(int(Save.le("nivel_" + tipo, 0)), 0, MAX)


static func lascas() -> int:
	return int(Save.le("lascas", 0))


static func engrenagens() -> int:
	return int(Save.le("engrenagens", 0))


static func ganha(l: int, e: int = 0) -> void:
	Save.grava("lascas", lascas() + l)
	if e > 0:
		Save.grava("engrenagens", engrenagens() + e)


static func pode(tipo: String) -> bool:
	var n: int = nivel(tipo)
	return n < MAX and lascas() >= LASCAS[n] and engrenagens() >= ENGRENAGENS[n]


static func pode_algo() -> bool:
	return TIPOS.any(func(t: String) -> bool: return pode(t))


static func compra(tipo: String) -> bool:
	if not pode(tipo):
		return false
	var n: int = nivel(tipo)
	Save.grava("lascas", lascas() - LASCAS[n])
	Save.grava("engrenagens", engrenagens() - ENGRENAGENS[n])
	Save.grava("nivel_" + tipo, n + 1)
	return true


## Começar de novo: tudo volta ao zero.
static func zera() -> void:
	for k: String in ["lascas", "engrenagens", "nivel_armadura", "nivel_arma", "nivel_golpes", "baus"]:
		Save.grava(k, 0)
	for r in range(1, 5):
		Save.grava("etapa_%d" % r, -1)
		Save.grava("coleta_%d" % r, 0)


## Nome e explicação do nível `n` (1 a 5).
static func texto(tipo: String, n: int, classe: String) -> Array:
	match tipo:
		"armadura":
			return ["Armadura de " + METAL[n - 1], "Mais um coração de vida."]
		"arma":
			return [str({"guerreiro": "Espada", "arqueiro": "Arco", "mago": "Cajado"}[classe]) + " de " + METAL[n - 1], "Todos os golpes ficam 15% mais fortes."]
	return GOLPES[n - 1]
