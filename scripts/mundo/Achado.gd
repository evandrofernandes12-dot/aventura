class_name Achado
extends RefCounted
## O que se quebra e o que se abre em cada época: cada lugar guarda as Lascas do Tempo do seu jeito.
## Mar e deserto ficam com os vasos de barro e o baú de madeira.

const QUEBRA: Array[String] = ["os barris", "os tonéis", "os ovos de pedra", "os vasos", "as cápsulas de energia", "as ampulhetas", "os vasos", "as caixas de pesca"]
const COFRE: Array[String] = ["baú de viagem", "arca congelada", "geodo fóssil", "baú", "cofre de energia", "cofre do tempo", "baú", "baú de mergulhador"]
const COR: Array[Color] = [Color(0.8, 0.6, 0.35), Color(0.6, 0.85, 1.0), Color(0.75, 0.5, 1.0), Color(1.0, 0.8, 0.5), Color(0.3, 0.9, 1.0), Color(0.75, 0.4, 1.0), Color(1.0, 0.8, 0.5), Color(0.6, 0.75, 0.75)]
const FERRO := Color(0.16, 0.16, 0.18)


## Malha do que se quebra com um golpe.
static func quebravel(r: int) -> ArrayMesh:
	var f := Forma.new()
	match r:
		0: # barril da vila
			_barril(f, Color(0.3, 0.17, 0.09), Color(0.2, 0.17, 0.15), 0.31, 0.85)
		1: # tonel nórdico coberto de gelo
			_barril(f, Color(0.2, 0.15, 0.13), FERRO, 0.3, 0.8)
			for i in 9:
				var a: float = i * 0.71
				f.cil(0.045, 0.0, 0.16 + 0.12 * absf(sin(i * 2.3)), Vector3(cos(a) * 0.3, 0.72, sin(a) * 0.3), Color(0.55, 0.78, 0.92), Vector3(180, 0, 0), Forma.CENA, 5)
			f.bola(0.33, Vector3(0, 0.8, 0), Color(0.8, 0.88, 0.95), Vector3(1, 0.3, 1), Vector3.ZERO, Forma.CENA)
			for sx: float in [-1.0, 1.0]: # chifres amarrados
				f.osso(Vector3(sx * 0.3, 0.45, -0.1), Vector3(sx * 0.5, 0.55, -0.12), 0.05, 0.035, Color(0.72, 0.66, 0.55))
				f.osso(Vector3(sx * 0.5, 0.55, -0.12), Vector3(sx * 0.53, 0.8, -0.1), 0.035, 0.005, Color(0.72, 0.66, 0.55))
		2: # ovo fossilizado num ninho de pedra, rachado, com cristal por dentro
			f.bola(0.3, Vector3(0, 0.42, 0), Color(0.36, 0.32, 0.27), Vector3(1, 1.4, 1), Vector3(0, 0, 9), Forma.CENA)
			for i in 11:
				var a: float = TAU * i / 11.0
				f.pedra(i % 3, Vector3(0.17, 0.13, 0.15), Vector3(cos(a) * 0.36, 0.06, sin(a) * 0.36), Color(0.3, 0.28, 0.25), Vector3(0, i * 50, 0), Forma.CENA)
			for q: Array in [[Vector3(-0.1, 0.72, -0.24), Vector3(0.02, 0.56, -0.29)], [Vector3(0.02, 0.56, -0.29), Vector3(-0.07, 0.42, -0.305)], [Vector3(-0.07, 0.42, -0.305), Vector3(0.09, 0.27, -0.28)], [Vector3(0.02, 0.56, -0.29), Vector3(0.17, 0.5, -0.25)]]:
				f.osso(q[0], q[1], 0.016, 0.012, Color(0.6, 0.25, 0.95), Forma.BRILHO)
			for i in 8: # pintas
				var a: float = i * 2.4
				f.bola(0.035, Vector3(cos(a) * 0.26, 0.3 + 0.07 * i, sin(a) * 0.26) * Vector3(1.0 - 0.05 * i, 1, 1.0 - 0.05 * i), Color(0.2, 0.17, 0.15), Vector3(1, 1, 1), Vector3.ZERO, Forma.CENA)
		4: # cápsula de energia
			f.cil(0.27, 0.22, 0.16, Vector3(0, 0.08, 0), Color(0.12, 0.13, 0.16), Vector3.ZERO, Forma.METAL, 8)
			f.cil(0.22, 0.27, 0.14, Vector3(0, 0.95, 0), Color(0.12, 0.13, 0.16), Vector3.ZERO, Forma.METAL, 8)
			f.cil(0.115, 0.115, 0.72, Vector3(0, 0.52, 0), Color(0.1, 0.62, 0.85), Vector3.ZERO, Forma.NEON, 10)
			for i in 4:
				var a: float = TAU * (i + 0.5) / 4.0
				f.osso(Vector3(cos(a) * 0.2, 0.14, sin(a) * 0.2), Vector3(cos(a) * 0.2, 0.9, sin(a) * 0.2), 0.024, 0.024, Color(0.3, 0.32, 0.36), Forma.METAL)
			for y: float in [0.34, 0.52, 0.7]:
				f.anel(0.15, 0.19, Vector3(0, y, 0), Color(0.3, 0.32, 0.36), Vector3.ZERO, Forma.METAL)
			f.caixa(Vector3(0.1, 0.05, 0.02), Vector3(0, 0.95, -0.255), Color(0.9, 0.2, 0.12), Vector3.ZERO, 0.0, Forma.NEON)
		5: # ampulheta
			for y: float in [0.05, 0.95]:
				f.cil(0.3, 0.3, 0.09, Vector3(0, y, 0), Color(0.16, 0.12, 0.2), Vector3.ZERO, Forma.METAL, 6)
				f.anel(0.27, 0.32, Vector3(0, y, 0), Color(0.5, 0.38, 0.2), Vector3.ZERO, Forma.METAL)
			f.cil(0.21, 0.03, 0.4, Vector3(0, 0.3, 0), Color(0.42, 0.45, 0.55), Vector3.ZERO, Forma.METAL, 14)
			f.cil(0.03, 0.21, 0.4, Vector3(0, 0.7, 0), Color(0.42, 0.45, 0.55), Vector3.ZERO, Forma.METAL, 14)
			f.cil(0.215, 0.09, 0.2, Vector3(0, 0.2, 0), Color(0.62, 0.25, 0.95), Vector3.ZERO, Forma.NEON, 14)
			f.cil(0.05, 0.135, 0.16, Vector3(0, 0.62, 0), Color(0.62, 0.25, 0.95), Vector3.ZERO, Forma.NEON, 14)
			for i in 3:
				var a: float = TAU * i / 3.0
				f.osso(Vector3(cos(a) * 0.26, 0.09, sin(a) * 0.26), Vector3(cos(a) * 0.26, 0.91, sin(a) * 0.26), 0.026, 0.026, Color(0.5, 0.38, 0.2), Forma.METAL)
		7: # caixa de pesca com rede e boia
			for y in 4:
				for g in 4:
					var b := Basis(Vector3.UP, g * PI * 0.5)
					f.caixa(Vector3(0.74, 0.13, 0.04), b * Vector3(0, 0.1 + y * 0.17, 0.35), Color(0.2, 0.15, 0.11).lightened(0.07 * ((y + g) % 3)), Vector3(0, g * 90.0, 1.5 * sin(y * 3.0 + g)), 0.0, Forma.CENA)
			for sx: float in [-1.0, 1.0]:
				for sz: float in [-1.0, 1.0]:
					f.caixa(Vector3(0.08, 0.76, 0.08), Vector3(sx * 0.33, 0.38, sz * 0.33), Color(0.15, 0.11, 0.08), Vector3.ZERO, 0.0, Forma.CENA)
			f.bola(0.3, Vector3(0, 0.6, 0), Color(0.11, 0.13, 0.1), Vector3(1.05, 0.55, 1.05), Vector3.ZERO, Forma.CENA)
			f.bola(0.13, Vector3(0.14, 0.76, -0.1), Color(0.42, 0.14, 0.08), Vector3.ONE, Vector3.ZERO, Forma.CENA)
			f.anel(0.13, 0.17, Vector3(-0.15, 0.76, 0.05), Color(0.4, 0.33, 0.22), Vector3(20, 0, 15), Forma.CENA)
			for k in 7:
				f.osso(Vector3(-0.36 + k * 0.12, 0.72, -0.36), Vector3(-0.3 + k * 0.1, 0.2 + 0.1 * (k % 3), -0.39), 0.012, 0.012, Color(0.33, 0.32, 0.24))
		_: # ânfora antiga
			var cor: Color = Color(0.48, 0.32, 0.2) if r == 3 else Color(0.42, 0.36, 0.3)
			var antes := Vector2(0.05, 0.0)
			for q: Array in [[0.1, 0.08], [0.23, 0.3], [0.27, 0.48], [0.2, 0.68], [0.085, 0.8], [0.08, 0.95], [0.13, 1.0]]:
				f.cil(antes.x, q[0], float(q[1]) - antes.y, Vector3(0, (float(q[1]) + antes.y) * 0.5, 0), cor, Vector3.ZERO, Forma.CENA, 14)
				antes = Vector2(q[0], q[1])
			for sx: float in [-1.0, 1.0]:
				f.osso(Vector3(sx * 0.08, 0.92, 0), Vector3(sx * 0.21, 0.86, 0), 0.028, 0.028, cor, Forma.CENA)
				f.osso(Vector3(sx * 0.21, 0.86, 0), Vector3(sx * 0.21, 0.66, 0), 0.028, 0.024, cor, Forma.CENA)
	return f.malha()


static func _barril(f: Forma, mad: Color, aro: Color, r: float, h: float) -> void:
	for i in 14: # tábuas, cada uma de um tom
		var a: float = TAU * i / 14.0
		var c: Color = mad.lightened(0.09 * absf(sin(i * 5.1))).darkened(0.18 * absf(cos(i * 3.3)))
		var fora := Vector3(cos(a), 0, sin(a))
		var ant := Vector2(r * 0.8, 0.0)
		for q: Array in [[0.97, 0.25], [1.05, 0.5], [0.97, 0.75], [0.8, 1.0]]:
			var b := Vector2(r * float(q[0]), h * float(q[1]))
			var meio: Vector2 = (ant + b) * 0.5
			f.caixa(Vector3(0.05, ant.distance_to(b) + 0.012, TAU * r * 0.96 / 14.0), fora * meio.x + Vector3(0, meio.y, 0), c, Vector3(0, -rad_to_deg(a), rad_to_deg(atan2(ant.x - b.x, b.y - ant.y))), 0.0, Forma.CENA)
			ant = b
	f.cil(r * 0.78, r * 0.78, 0.04, Vector3(0, h - 0.05, 0), mad.darkened(0.25), Vector3.ZERO, Forma.CENA, 14)
	for q: Array in [[0.07, 0.86], [0.3, 1.02], [0.7, 1.02], [0.93, 0.86]]:
		f.cil(r * float(q[1]) + 0.045, r * float(q[1]) + 0.045, 0.055, Vector3(0, h * float(q[0]), 0), aro, Vector3.ZERO, Forma.METAL, 14)


## Monta em `n` o que se abre. Devolve a tampa: ela gira em X para trás ao abrir.
static func cofre(r: int, n: Node3D) -> Node3D:
	var f := Forma.new()
	var t := Forma.new()
	match r:
		0: # baú de viagem gasto, de couro e madeira
			var couro := Color(0.2, 0.12, 0.08)
			f.caixa(Vector3(1.15, 0.5, 0.7), Vector3(0, 0.27, 0), couro, Vector3.ZERO, 0.04, Forma.CENA)
			t.caixa(Vector3(1.17, 0.22, 0.72), Vector3(0, 0.1, -0.36), couro.lightened(0.05), Vector3.ZERO, 0.06, Forma.CENA)
			for sx: float in [-0.36, 0.36]:
				f.caixa(Vector3(0.09, 0.52, 0.73), Vector3(sx, 0.27, 0), Color(0.34, 0.2, 0.11), Vector3.ZERO, 0.01)
				t.caixa(Vector3(0.09, 0.24, 0.75), Vector3(sx, 0.1, -0.36), Color(0.34, 0.2, 0.11), Vector3.ZERO, 0.01)
				t.caixa(Vector3(0.13, 0.12, 0.03), Vector3(sx, -0.02, -0.74), Color(0.45, 0.36, 0.2), Vector3.ZERO, 0.01, Forma.METAL)
			for sx: float in [-1.0, 1.0]:
				for sz: float in [-1.0, 1.0]:
					f.caixa(Vector3(0.14, 0.14, 0.14), Vector3(sx * 0.53, 0.09, sz * 0.3), Color(0.38, 0.31, 0.2), Vector3.ZERO, 0.02, Forma.METAL)
			f.osso(Vector3(-0.63, 0.32, -0.12), Vector3(-0.63, 0.32, 0.12), 0.025, 0.025, Color(0.34, 0.2, 0.11))
			f.osso(Vector3(0.63, 0.32, -0.12), Vector3(0.63, 0.32, 0.12), 0.025, 0.025, Color(0.34, 0.2, 0.11))
		1: # arca nórdica presa no gelo
			var mad := Color(0.17, 0.12, 0.1)
			f.caixa(Vector3(1.15, 0.52, 0.7), Vector3(0, 0.28, 0), mad, Vector3.ZERO, 0.03, Forma.CENA)
			t.caixa(Vector3(1.2, 0.14, 0.76), Vector3(0, 0.05, -0.36), mad.lightened(0.05), Vector3.ZERO, 0.03, Forma.CENA)
			t.prisma(Vector3(0.74, 0.2, 1.16), Vector3(0, 0.22, -0.36), mad, Vector3(0, 90, 0), Forma.CENA)
			for sx: float in [-1.0, 1.0]:
				f.caixa(Vector3(0.07, 0.6, 0.76), Vector3(sx * 0.5, 0.3, 0), FERRO, Vector3.ZERO, 0.01, Forma.METAL)
				for sz: float in [-1.0, 1.0]: # cabeças de dragão nas pontas
					t.osso(Vector3(sx * 0.56, 0.12, -0.36 + sz * 0.3), Vector3(sx * 0.68, 0.42, -0.36 + sz * 0.36), 0.05, 0.035, mad.lightened(0.12))
					t.osso(Vector3(sx * 0.68, 0.42, -0.36 + sz * 0.36), Vector3(sx * 0.82, 0.38, -0.36 + sz * 0.36), 0.045, 0.015, mad.lightened(0.12))
			for i in 9:
				var a: float = i * 0.9
				f.cil(0.12, 0.0, 0.34 + 0.3 * absf(sin(i * 1.9)), Vector3(cos(a) * 0.66, 0.12, 0.05 + sin(a) * 0.46), Color(0.42, 0.68, 0.85), Vector3(20 * sin(a), 0, -24 * cos(a)), Forma.CENA, 5)
			f.caixa(Vector3(0.2, 0.22, 0.05), Vector3(0, 0.42, -0.37), FERRO, Vector3.ZERO, 0.02, Forma.METAL)
			for q: Array in [[Vector3(0, 0.5, -0.4), Vector3(0, 0.34, -0.4)], [Vector3(0, 0.46, -0.4), Vector3(0.05, 0.41, -0.4)], [Vector3(0, 0.42, -0.4), Vector3(0.05, 0.37, -0.4)]]:
				f.osso(q[0], q[1], 0.011, 0.011, Color(0.4, 0.85, 1.0), Forma.BRILHO)
		2: # geodo: pedra partida ao meio, cheia de cristal
			var pedra := Color(0.29, 0.26, 0.23)
			f.bola(0.55, Vector3(0, 0.22, 0), pedra, Vector3(1.1, 0.62, 0.85), Vector3.ZERO, Forma.CENA)
			f.cil(0.5, 0.5, 0.02, Vector3(0, 0.5, 0), Color(0.12, 0.05, 0.2), Vector3.ZERO, Forma.CENA, 12)
			for i in 15:
				var a: float = i * 2.4
				var d: float = 0.09 * sqrt(i)
				f.cil(0.045, 0.0, 0.2 + 0.05 * (i % 3), Vector3(cos(a) * d, 0.55, sin(a) * d * 0.8), Color(0.5, 0.2, 0.85).lerp(Color(0.75, 0.5, 1.0), 0.33 * (i % 3)), Vector3(sin(a) * 26, 0, -cos(a) * 26), Forma.NEON, 5)
			t.bola(0.56, Vector3(0, 0.0, -0.36), pedra.lightened(0.05), Vector3(1.1, 0.68, 0.87), Vector3.ZERO, Forma.CENA)
			for i in 4: # um fóssil enrolado na casca
				t.anel(0.05 + 0.05 * i, 0.085 + 0.05 * i, Vector3(0.0, 0.33 - 0.035 * i, -0.52 - 0.03 * i), Color(0.55, 0.48, 0.38), Vector3(-26, 0, 0), Forma.CENA)
			f.cil(0.53, 0.53, 0.05, Vector3(0, 0.5, 0), Color(0.4, 0.13, 0.75), Vector3.ZERO, Forma.NEON, 14)
			for i in 13: # cristais que furam a casca na emenda
				var a: float = TAU * i / 13.0 + 0.2 * sin(i * 3.0)
				f.cil(0.05 + 0.02 * (i % 3), 0.0, 0.24 + 0.09 * (i % 3), Vector3(cos(a) * 0.6, 0.52, sin(a) * 0.47), Color(0.45, 0.18, 0.8).lerp(Color(0.78, 0.55, 1.0), 0.4 * (i % 3)), Vector3(sin(a) * 62, 0, -cos(a) * 62), Forma.NEON, 5)
			for i in 7:
				var a: float = TAU * i / 7.0
				f.pedra(i % 3, Vector3(0.24, 0.18, 0.2), Vector3(cos(a) * 0.66, 0.06, sin(a) * 0.5), pedra.darkened(0.15), Vector3(0, i * 40, 0), Forma.CENA)
		7: # baú de ferro de mergulhador, com escotilha de latão
			var aco7 := Color(0.13, 0.17, 0.18)
			f.caixa(Vector3(1.15, 0.52, 0.72), Vector3(0, 0.27, 0), aco7, Vector3.ZERO, 0.05, Forma.METAL)
			t.caixa(Vector3(1.19, 0.2, 0.76), Vector3(0, 0.08, -0.36), aco7.lightened(0.05), Vector3.ZERO, 0.05, Forma.METAL)
			t.anel(0.17, 0.25, Vector3(0, 0.19, -0.36), Mascara.LATAO, Vector3.ZERO, Forma.METAL)
			t.cil(0.18, 0.18, 0.02, Vector3(0, 0.19, -0.36), Color(0.03, 0.14, 0.15), Vector3.ZERO, Forma.METAL, 16)
			for i in 12:
				var a: float = TAU * i / 12.0
				t.bola(0.022, Vector3(cos(a) * 0.21, 0.215, -0.36 + sin(a) * 0.21), Mascara.LATAO, Vector3.ONE, Vector3.ZERO, Forma.METAL)
			for sx: float in [-1.0, 1.0]:
				f.caixa(Vector3(0.1, 0.55, 0.76), Vector3(sx * 0.4, 0.27, 0), Mascara.LATAO, Vector3.ZERO, 0.01, Forma.METAL)
				t.caixa(Vector3(0.1, 0.23, 0.8), Vector3(sx * 0.4, 0.08, -0.36), Mascara.LATAO, Vector3.ZERO, 0.01, Forma.METAL)
			f.cil(0.1, 0.1, 0.05, Vector3(0, 0.4, -0.37), Mascara.LATAO, Vector3(90, 0, 0), Forma.METAL, 10)
			f.cil(0.035, 0.035, 0.06, Vector3(0, 0.4, -0.375), Color(0.3, 0.9, 0.85), Vector3(90, 0, 0), Forma.BRILHO, 8)
		4: # cofre de alta segurança
			var aco := Color(0.14, 0.15, 0.18)
			f.caixa(Vector3(1.15, 0.5, 0.74), Vector3(0, 0.27, 0), aco, Vector3.ZERO, 0.08, Forma.METAL)
			f.caixa(Vector3(1.18, 0.035, 0.77), Vector3(0, 0.44, 0), Color(0.1, 0.7, 0.95), Vector3.ZERO, 0.0, Forma.NEON)
			t.caixa(Vector3(1.15, 0.2, 0.74), Vector3(0, 0.08, -0.36), aco.lightened(0.06), Vector3.ZERO, 0.08, Forma.METAL)
			t.cil(0.17, 0.17, 0.05, Vector3(0, 0.19, -0.36), Color(0.3, 0.32, 0.36), Vector3.ZERO, Forma.METAL, 8)
			t.cil(0.09, 0.09, 0.06, Vector3(0, 0.2, -0.36), Color(0.1, 0.8, 1.0), Vector3.ZERO, Forma.BRILHO, 8)
			for sx: float in [-1.0, 1.0]:
				f.caixa(Vector3(0.12, 0.62, 0.2), Vector3(sx * 0.56, 0.31, -0.24), Color(0.28, 0.3, 0.34), Vector3.ZERO, 0.03, Forma.METAL)
				f.caixa(Vector3(0.03, 0.3, 0.05), Vector3(sx * 0.56, 0.33, -0.35), Color(0.95, 0.3, 0.1), Vector3.ZERO, 0.0, Forma.NEON)
		5: # cofre do tempo: mostrador de relógio na tampa
			var roxo := Color(0.13, 0.09, 0.18)
			f.caixa(Vector3(1.12, 0.5, 0.74), Vector3(0, 0.27, 0), roxo, Vector3.ZERO, 0.03, Forma.CENA)
			t.caixa(Vector3(1.16, 0.18, 0.78), Vector3(0, 0.08, -0.36), roxo.lightened(0.05), Vector3.ZERO, 0.03, Forma.CENA)
			t.cil(0.3, 0.3, 0.05, Vector3(0, 0.19, -0.36), Color(0.07, 0.05, 0.1), Vector3.ZERO, Forma.METAL, 24)
			t.anel(0.28, 0.33, Vector3(0, 0.2, -0.36), Color(0.5, 0.38, 0.2), Vector3.ZERO, Forma.METAL)
			for i in 12:
				var a: float = TAU * i / 12.0
				t.caixa(Vector3(0.018, 0.02, 0.05), Vector3(sin(a) * 0.24, 0.22, -0.36 + cos(a) * 0.24), Color(0.7, 0.3, 1.0), Vector3(0, rad_to_deg(a), 0), 0.0, Forma.BRILHO)
			t.osso(Vector3(0, 0.23, -0.36), Vector3(0.11, 0.23, -0.5), 0.014, 0.006, Color(0.8, 0.45, 1.0), Forma.BRILHO)
			t.osso(Vector3(0, 0.23, -0.36), Vector3(-0.03, 0.23, -0.16), 0.014, 0.006, Color(0.8, 0.45, 1.0), Forma.BRILHO)
			for sx: float in [-1.0, 1.0]:
				for sz: float in [-1.0, 1.0]:
					f.cil(0.07, 0.05, 0.6, Vector3(sx * 0.54, 0.3, sz * 0.35), Color(0.5, 0.38, 0.2), Vector3.ZERO, Forma.METAL, 8)
		_: # baú de madeira
			var mad := Color(0.36, 0.22, 0.13) if r == 3 else Color(0.2, 0.16, 0.12)
			f.caixa(Vector3(1.1, 0.55, 0.72), Vector3(0, 0.28, 0), mad, Vector3.ZERO, 0.05, Forma.CENA)
			t.cil(0.36, 0.36, 1.1, Vector3(0, 0, -0.36), mad.lightened(0.08), Vector3(0, 0, 90), Forma.CENA, 14)
			for sx: float in [-0.42, 0.42]:
				f.caixa(Vector3(0.1, 0.6, 0.78), Vector3(sx, 0.29, 0), Boneco.LATAO, Vector3.ZERO, 0.02, Forma.METAL)
				t.cil(0.39, 0.39, 0.1, Vector3(sx, 0, -0.36), Boneco.LATAO, Vector3(0, 0, 90), Forma.METAL, 14)
			t.bola(0.1, Vector3(0, 0, -0.76), Color(0.4, 0.9, 1.0), Vector3(1, 1.2, 0.6), Vector3.ZERO, Forma.BRILHO)
	f.no(n)
	var tampa := Node3D.new()
	tampa.position = Vector3(0, 0.55, 0.36)
	n.add_child(tampa)
	t.no(tampa)
	return tampa
