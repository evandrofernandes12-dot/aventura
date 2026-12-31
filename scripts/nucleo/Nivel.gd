class_name Nivel
extends RefCounted
## Dificuldade escolhida no começo. Todos os números que mudam de um nível para o outro ficam aqui.
## Cada lista é [Normal, Difícil, Pesadelo].

const NOMES: Array[String] = ["Normal", "Difícil", "Pesadelo"]
const FRASES: Array[String] = ["Inimigos espertos, mas justos", "Bate mais forte, erra menos", "Quase nenhum erro é perdoado"]
const CORES: Array[Color] = [Color(0.42, 0.62, 0.78), Color(0.86, 0.5, 0.2), Color(0.78, 0.12, 0.18)]
static var n: int = 0


static func escolhe(i: int) -> void:
	n = clampi(i, 0, 2)
	Save.grava("dificuldade", n)


static func inimigo(v: int) -> int: # vida dos inimigos comuns
	return ceili(v * [1.6, 2.2, 2.8][n])


static func chefe(v: int) -> int:
	return ceili(v * [2.0, 2.4, 2.4][n])


static func fere(d: int) -> int: # dano que o herói leva (2 = um coração)
	return ceili(d * [1.0, 1.5, 2.0][n]) if d > 1 else [1, 2, 2][n]


static func aviso() -> float: # tempo que o inimigo leva para armar o golpe
	return [0.95, 0.8, 0.68][n]


static func descanso() -> float:
	return [0.85, 0.65, 0.45][n]


static func ritmo() -> float: # pressa dos chefões
	return [1.0, 1.1, 1.2][n]


static func aberto() -> float: # quanto tempo o chefão fica tonto
	return [0.95, 0.85, 0.72][n]


static func atacantes() -> int: # quantos podem atacar ao mesmo tempo
	return [2, 3, 3][n]


static func esperto() -> float: # chance de desviar ou se defender do golpe
	return [0.22, 0.42, 0.62][n]


static func emenda() -> float: # chance de emendar o segundo golpe
	return [0.25, 0.5, 0.75][n]


static func paciencia() -> int: # golpes seguidos que ele aceita antes de se defender
	return [4, 3, 2][n]


static func mira() -> float: # quanto o tiro adivinha para onde o herói corre
	return [0.3, 0.6, 0.9][n]


static func tiro() -> float:
	return [1.0, 1.15, 1.3][n]


static func guarda() -> float: # golpes que o escudo aguenta, em meios corações
	return [8.0, 6.0, 4.0][n]


static func folga() -> float: # tempo protegido depois de apanhar
	return [1.1, 0.95, 0.8][n]


static func coracoes_chefe() -> int:
	return [2, 1, 1][n]


static func recupera() -> float: # vida que o chefão recupera quando o herói cai
	return [0.2, 0.25, 0.25][n]


## O inimigo solta coração? Com pouca vida a chance é bem maior.
static func solta_coracao(h: Heroi) -> bool:
	var mal: bool = h.vida * 3 <= h.vida_max()
	return randf() < ([1.0, 0.65, 0.4][n] if mal else [0.45, 0.25, 0.12][n])


static func onda(base: int) -> int: # inimigos em cada emboscada
	return base + [1, 1, 2][n]


static func ameaca() -> float: # segundos entre um perigo do cenário e outro
	return randf_range(9.0, 13.0) * [1.0, 0.7, 0.5][n]
