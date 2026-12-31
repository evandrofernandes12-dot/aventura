class_name Chegada
extends RefCounted
## Trilha de chegada de cada época: um vale comprido entre o portal e a aldeia (no futuro, uma fila de ilhas).
## Só forma do chão e cenário; o que acontece nela fica em Jornada.gd.

const FOSSO: float = 112.0 # meio do buraco com pedras para pular
const FOSSOS: Array[float] = [112.0, 256.0]
const FIM: float = 330.0 # no futuro as ilhas acabam antes
const PERIGO: float = -2.4
const PEDRAS: Array[Vector2] = [Vector2(-1.2, 115.2), Vector2(1.2, 112.0), Vector2(-1.0, 108.8)] # x contado a partir do meio da trilha
const RAIO_PEDRA: float = 1.35
static var ligada: bool = true # desligada enquanto a natureza antiga é plantada


## Épocas que têm trilha.
static func tem() -> bool:
	return Mundo.regiao >= 1 and Mundo.regiao <= 4


static func eixo(z: float) -> float:
	if Mundo.regiao == 4 or z < 60.0:
		return 0.0
	if z > 230.0: # reto no segundo buraco, para o pulo sair certo
		z = lerpf(z, FOSSOS[1], 1.0 - smoothstep(9.0, 24.0, absf(z - FOSSOS[1])))
	return sin((z - 64.0) * 0.055) * 9.0 * smoothstep(62.0, 78.0, z) + sin((z - 150.0) * 0.031) * 7.0 * smoothstep(150.0, 172.0, z)


static func largura(z: float) -> float:
	var l: float = 7.5 + 5.0 * (1.0 - smoothstep(9.0, 15.0, absf(z - arena().y)))
	if z > 150.0:
		l += 6.5 * (1.0 - smoothstep(9.0, 17.0, absf(z - 286.0))) + 5.5 * (1.0 - smoothstep(9.0, 16.0, absf(z - 184.0))) + 4.0 * (1.0 - smoothstep(16.0, 24.0, absf(z - 227.0)))
	return l


static func _p(z: float) -> Vector2:
	return Vector2(eixo(z), z)


static func inicio() -> Vector2:
	return _p(138.0)


static func arena() -> Vector2:
	return Vector2(0, 109) if Mundo.regiao == 4 else Vector2(sin(28.0 * 0.055) * 9.0, 92)


static func sinos() -> Vector2:
	return Vector2(0, 78) if Mundo.regiao == 4 else _p(70.5)


## Onde ficam as duas cortinas de tempo.
static func cortina(i: int) -> float:
	return ([97.0, 70.6] if Mundo.regiao == 4 else [79.0, 63.0])[i]


static func caminho() -> Array[Vector2]:
	var c: Array[Vector2] = []
	if tem() and Mundo.regiao != 4:
		var z: float = 326.0
		while z > 60.0:
			c.append(_p(z))
			z -= 5.0
	elif tem():
		for q: Vector2 in [Vector2(0, 270.5), Vector2(0, 261), Vector2(0.8, 256.7), Vector2(-0.8, 252.7), Vector2(0, 247), Vector2(0, 230), Vector2(0.8, 225.2), Vector2(-0.8, 221.2), Vector2(0, 216), Vector2(0, 199.6), Vector2(0.8, 194.7), Vector2(-0.8, 190.7), Vector2(0.8, 186.7), Vector2(0, 182), Vector2(0, 162), Vector2(-0.8, 157.2), Vector2(0.8, 153.2)]:
			c.append(q)
		for z: float in [146.0, 134.0, 129.0, 124.6, 109.0, 97.5, 93.3, 88.9, 78.0, 70.5, 66.0]:
			c.append(Vector2(0, z))
	return c


## Cava o vale no meio das montanhas.
static func altura(x: float, z: float, h: float, a: float, b: float) -> float:
	if not ligada or z < 57.0 or z > FIM + 14.0:
		return h
	var d: float = absf(x - eixo(z))
	var l: float = largura(z)
	if d > l + 14.0:
		return h
	var dentro: float = (1.0 - smoothstep(l, l + 10.0, d)) * smoothstep(57.0, 63.0, z) * (1.0 - smoothstep(FIM, FIM + 10.0, z))
	var chao: float = maxf(0.45 + a * 1.6 + b * 0.8, 0.35)
	for q in FOSSOS:
		var dq: float = absf(z - q)
		if q > 200.0: # beira baixa e plana, para dar para pousar
			chao = lerpf(0.45, chao, smoothstep(8.0, 14.0, dq))
		chao = lerpf(chao, -9.0, 1.0 - smoothstep(4.6, 6.4 if q < 200.0 else 5.8, dq))
	return lerpf(h, chao, dentro)


## Não deixa subir o paredão.
static func prende(p: Vector3) -> Vector3:
	if tem() and Mundo.regiao != 4 and p.z > 62.0:
		var l: float = largura(p.z) + 2.6
		p.x = clampf(p.x, eixo(p.z) - l, eixo(p.z) + l)
	return p


## Árvore plantada antes da trilha existir e que ficaria no meio dela.
static func atrapalha(p: Vector3) -> bool:
	return tem() and Mundo.regiao != 4 and p.z > 58.5 and p.z < FIM + 12.0 and absf(p.x - eixo(p.z)) < largura(p.z) + 9.0


static func monta(m: Mundo) -> void:
	if not tem():
		return
	var pi: Vector2 = _p(279.5 if Mundo.regiao == 4 else 327.0)
	m.abre_portal(Mundo.no_chao(pi.x, pi.y), ["", "volta", "volta_norte", "volta_vale", "volta_deserto"][Mundo.regiao], ["", "VILA DOS TEMPOS ATUAIS", "MONTANHAS DO NORTE", "VALE DOS DINOSSAUROS", "IMPÉRIO DO SOL ETERNO"][Mundo.regiao])
	var f: Forma = m._forma()
	_arena(m, f, arena(), 11.3)
	if Mundo.regiao != 4:
		_pedras(m, f, 0.0)
	f.no(m)
	f = Forma.new()
	var g: Dictionary = Travessia.medidas()
	_arena(m, f, _p(g["praca"][0]), float(g["praca"][1]) - (0.2 if Mundo.regiao != 4 else -0.6))
	f.no(m)
	f = Forma.new()
	_arena(m, f, _p(g["vigia"][0]), float(g["vigia"][1]) - (0.7 if Mundo.regiao != 4 else 0.0))
	if Mundo.regiao != 4:
		_pedras(m, f, FOSSOS[1] - FOSSO)
	f.no(m)
	if Mundo.regiao != 4: # em pedaços, para só desenhar o que está perto
		for b in 6:
			f = Forma.new()
			_beira(m, f, 64.0 + b * 43.0, 107.0 + b * 43.0, b)
			f.no(m).visibility_range_end = 105.0
		_marcos(m)


static func _cor() -> Color:
	return [Color.WHITE, Neve.GELO, Color(1.0, 0.5, 0.15), Deserto.OURO, Futuro.CIANO][Mundo.regiao]


## Colunas em volta do lugar do cerco e do pátio dos sinos.
static func _arena(m: Mundo, f: Forma, c: Vector2, longe: float) -> void:
	var pedra: Color = [Mundo.PEDRA, Color(0.45, 0.5, 0.66), Color(0.5, 0.44, 0.38), Color(0.86, 0.68, 0.42), Futuro.BRANCO][Mundo.regiao]
	for k in 8:
		var a: float = TAU * (k + 0.5) / 8.0
		var p := c + Vector2(cos(a), sin(a)) * longe
		if absf(p.x - eixo(p.y)) < 3.0:
			continue
		var y: float = Mundo.altura(p.x, p.y)
		if y < -5.0 or y > 6.0:
			continue
		var alto: float = 2.2 + 0.9 * float((k * 3) % 4)
		if Mundo.regiao == 2: # costelas gigantes
			f.osso(Vector3(p.x, y - 0.2, p.y), Vector3(p.x, y + alto * 0.8, p.y), 0.34, 0.26, Vale.OSSO, Forma.CENA)
			f.osso(Vector3(p.x, y + alto * 0.8, p.y), Vector3(lerpf(p.x, c.x, 0.2), y + alto * 1.5, lerpf(p.y, c.y, 0.2)), 0.26, 0.07, Vale.OSSO, Forma.CENA)
		else:
			f.caixa(Vector3(1.3, 0.4, 1.3), Vector3(p.x, y + 0.1, p.y), pedra.darkened(0.12), Vector3.ZERO, 0.08)
			f.cil(0.46, 0.4, alto, Vector3(p.x, y + alto * 0.5, p.y), pedra, Vector3(k * 1.5, 0, 2 - k), Forma.CENA, 10)
			f.anel(0.4, 0.52, Vector3(p.x, y + alto * 0.7, p.y), _cor(), Vector3.ZERO, Forma.BRILHO)
		m._cilindro(p.x, p.y, 0.6, 5.0)


## Pedras para pular no buraco, e o que tem lá embaixo.
static func _pedras(m: Mundo, f: Forma, mais: float) -> void:
	var cor: Color = [Color.WHITE, Color(0.62, 0.7, 0.86), Color(0.4, 0.34, 0.34), Color(0.88, 0.7, 0.45)][Mundo.regiao]
	for i in PEDRAS.size():
		var c: Vector3 = pedra(i, mais)
		f.cil(RAIO_PEDRA * 0.75, RAIO_PEDRA, 6.0, c - Vector3(0, 3.0, 0), cor.darkened(0.18), Vector3(0, i * 30, 0), Forma.FOSCO, 10)
		f.cil(RAIO_PEDRA + 0.08, RAIO_PEDRA, 0.24, c - Vector3(0, 0.12, 0), cor.lightened(0.14), Vector3(0, i * 30, 0), Forma.FOSCO, 10)
		var s := CylinderShape3D.new()
		s.radius = RAIO_PEDRA
		s.height = 6.0
		m._colisor(s, Transform3D(Basis.IDENTITY, c - Vector3(0, 3.0, 0)))
	var n := MeshInstance3D.new()
	var q := PlaneMesh.new()
	q.size = Vector2(42, 15)
	n.mesh = q
	n.position = Vector3(eixo(FOSSO + mais), -2.9, FOSSO + mais)
	n.material_override = Mundo.luz([Color.WHITE, Color(0.25, 0.5, 0.95), Color(1.0, 0.36, 0.06), Color(0.5, 0.26, 0.7)][Mundo.regiao], 1.0 if Mundo.regiao != 2 else 1.5, 0.6 if Mundo.regiao != 2 else 1.0)
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.add_child(n)


static func pedra(i: int, mais: float = 0.0) -> Vector3:
	return Vector3(eixo(PEDRAS[i].y + mais) + PEDRAS[i].x, 0.75, PEDRAS[i].y + mais)


static func no_fosso(z: float, folga: float) -> bool:
	return absf(z - FOSSOS[0]) < folga or absf(z - FOSSOS[1]) < folga


## Árvores, pedras e enfeites dos dois lados da trilha.
static func _beira(m: Mundo, f: Forma, z0: float, z1: float, bloco: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 700 + Mundo.regiao + bloco * 10
	var pinheiros: Array[Transform3D] = []
	var troncos: Array[Transform3D] = []
	var copas: Array[Transform3D] = []
	var cores: Array[Color] = []
	var tufos: Array[Transform3D] = []
	var ct: Array[Color] = []
	for i in 48:
		var z: float = z0 + (z1 - z0) * i / 48.0
		if no_fosso(z, 7.5):
			continue
		var lado: float = -1.0 if i % 2 == 0 else 1.0
		var l: float = largura(z)
		var x: float = eixo(z) + lado * (l + rng.randf_range(0.6, 4.2))
		var y: float = Mundo.altura(x, z)
		if y > 6.0: # paredão: não pendura nada
			x = eixo(z) + lado * (l + 0.6)
			y = Mundo.altura(x, z)
		var h: float = rng.randf_range(4.0, 7.0)
		match Mundo.regiao:
			1:
				pinheiros.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * h * 0.115), Vector3(x, y - 0.4, z)))
			2:
				if i % 3 != 2:
					(troncos if i % 4 < 2 else copas).append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * h * 0.17), Vector3(x, y - 0.1, z)))
			3:
				if i % 3 == 0: # árvore que a seca matou
					troncos.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * h * 0.13), Vector3(x, y - 0.1, z)))
				elif i % 3 == 1:
					f.pedra(i % 3, Vector3(1.3, 1.0, 1.2) * h * 0.22, Vector3(x, y + 0.2, z), Color(0.6, 0.45, 0.32), Vector3(0, rng.randf() * 360.0, 0), Forma.CENA)
		if i % 2 == 0: # pedrinhas e cristais perto do caminho
			var px: float = eixo(z) - lado * (l - rng.randf_range(0.2, 1.6))
			var t: float = rng.randf_range(0.3, 0.75)
			var c := Vector3(px, Mundo.altura(px, z), z)
			if i % 6 == 0:
				for k in 3:
					f.cil(0.18 * t, 0.0, (1.3 + 0.5 * k) * t, c + Vector3(cos(k * 2.1) * 0.25, 0.5 * t, sin(k * 2.1) * 0.25), Color(0.3, 0.12, 0.55).lerp(Color(0.12, 0.08, 0.22), 0.3 * k), Vector3(sin(k * 2.1) * 20, 0, -cos(k * 2.1) * 20), Forma.BRILHO if Mundo.regiao != 1 else Forma.METAL, 5)
			else:
				f.pedra(i % 3, Vector3.ONE * t, c + Vector3(0, t * 0.15, 0), [Color.WHITE, Color(0.5, 0.55, 0.7), Color(0.4, 0.38, 0.34), Color(0.62, 0.47, 0.33)][Mundo.regiao], Vector3(0, rng.randf() * 360.0, 0), Forma.CENA)
	if Mundo.regiao == 2:
		for i in 120:
			var z: float = rng.randf_range(z0 - 2.0, z1)
			var d: float = rng.randf_range(2.6, largura(z) + 1.0) * (-1.0 if i % 2 == 0 else 1.0)
			if no_fosso(z, 7.0):
				continue
			var x: float = eixo(z) + d
			tufos.append(Mundo._solta(Vector3(x, Mundo.altura(x, z) - 0.06, z), rng.randf_range(0.5, 1.0), rng))
			ct.append(Color(0.3, 0.6, 0.14).lerp(Color(0.6, 0.8, 0.2), rng.randf()))
		m._copias(Mundo.velha(false), null, troncos, [], 88.0, true)
		m._copias(Mundo.velha(true), null, copas, [], 88.0, true)
		m._copias(Mundo._tufo(), Mundo._folha("capim", 0.16, 1.9), tufos, ct, 60.0, false)
	elif Mundo.regiao == 1:
		m._copias(Mundo.velha(true, "pinheiro"), null, pinheiros, [], 88.0, true)
	elif not troncos.is_empty():
		m._copias(Mundo.velha(false), null, troncos, [], 88.0, true)
	# tochas marcam o caminho
	var z: float = z1 - 8.0
	while z > z0 + 2.0:
		if not no_fosso(z, 6.0) and absf(z - 286.0) > 11.0 and absf(z - 184.0) > 10.0:
			for sx: float in [-3.4, 3.4]:
				var x: float = eixo(z) + sx
				var h: float = Mundo.altura(x, z)
				f.cil(0.1, 0.13, 1.7, Vector3(x, h + 0.8, z), Mundo.MADEIRA, Vector3.ZERO, Forma.FOSCO, 7)
				f.cil(0.13, 0.22, 0.26, Vector3(x, h + 1.7, z), Color(0.25, 0.25, 0.32), Vector3.ZERO, Forma.FOSCO, 7)
				Mundo.fogo(m, Vector3(x, h + 1.85, z), 0.8)
				m._cilindro(x, z, 0.2)
		z -= 12.0


## Coisas enormes que dão cara própria a cada trecho da travessia.
static func _marcos(m: Mundo) -> void:
	var gelo: ShaderMaterial = Abissal.pedra(Vector3(0.62, 0.7, 0.82), 0.3)
	var osso: ShaderMaterial = Abissal.pedra(Vector3(0.6, 0.6, 0.56), 0.35)
	var pedra_: ShaderMaterial = Abissal.pedra(Vector3(0.8, 0.56, 0.42), 0.25)
	## nome, z, lado, quanto entra no caminho, giro, tamanho, quanto afunda, material
	var lista: Array = [[],
		[["navio", 300.0, -1.0, 1.5, 20.0, 0.9, 0.6, gelo], ["ossada", 226.0, 1.0, 2.0, 60.0, 1.0, 0.2, osso], ["estatua", 243.0, 1.0, 1.0, 150.0, 1.0, 0.3, gelo], ["estatua", 198.0, -1.0, 1.0, 205.0, 1.0, 0.3, gelo], ["navio", 160.0, 1.0, 0.5, 160.0, 0.8, 0.8, gelo]],
		[["ossada", 304.0, 1.0, 2.0, 30.0, 1.25, 0.2, osso], ["ossada", 270.0, -1.0, 1.0, 110.0, 0.8, 0.2, osso], ["ossada", 226.0, 1.0, 2.0, 80.0, 1.4, 0.3, osso], ["ossada", 166.0, -1.0, 1.0, 20.0, 1.0, 0.2, osso]],
		[["estatua", 306.0, -1.0, 1.5, 205.0, 1.4, 0.6, pedra_], ["estatua", 306.0, 1.0, 1.5, 155.0, 1.4, 0.6, pedra_], ["navio", 226.0, 1.0, 1.0, 30.0, 0.95, 1.4, pedra_], ["coluna", 247.0, -1.0, 2.5, 0.0, 1.0, 0.3, pedra_], ["coluna", 247.0, 1.0, 2.5, 40.0, 1.0, 0.3, pedra_], ["coluna", 204.0, -1.0, 2.0, 80.0, 1.1, 0.4, pedra_], ["coluna", 204.0, 1.0, 2.0, 120.0, 1.1, 0.4, pedra_], ["ossada", 164.0, 1.0, 1.0, 20.0, 0.9, 0.4, osso]]][Mundo.regiao]
	for q: Array in lista:
		var x: float = eixo(q[1]) + float(q[2]) * (largura(q[1]) + 2.5 - float(q[3]))
		Abissal.poe(m, q[0], Vector3(x, Mundo.altura(x, q[1]) - float(q[6]), q[1]), Vector3(0, q[4], 0), q[5], q[7], 140.0)
