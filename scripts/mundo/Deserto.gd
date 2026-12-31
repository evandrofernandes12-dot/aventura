class_name Deserto
extends RefCounted
## Império do Sol Parado: oásis, dunas com espelhos, portão do templo, avenida das bolas de pedra e a arena da Naja.

const CAMINHO: Array[Vector2] = [Vector2(0, 58), Vector2(0, 38), Vector2(-4, 30), Vector2(-3, 18), Vector2(4, 4), Vector2(-3, -12), Vector2(0, -24), Vector2(0, -38), Vector2(0, -70)]
const PRACA := Vector2(0, 28)
const ARENA := Vector2(0, -70)
const CASAS: Array = [[-14.0, 38.0, -72.0, 0], [14.5, 38.0, 74.0, 1], [15.5, 22.5, 108.0, 3]]
const LAGO := Vector2(-17, 23)
const OBELISCO := Vector2(8, 13.5)
const ESPELHOS: Array[Vector2] = [Vector2(-17, 5), Vector2(18, -5), Vector2(-15, -16)]
const ALTO: float = 5.4 # altura da luz
const PORTA_Z: float = -30.0
const PISTAS: Array[float] = [-37.0, -42.0, -47.0, -52.0]
const AREIA := Color(0.7, 0.55, 0.38)
const TURQUESA := Color(0.07, 0.26, 0.27)
const CORAL := Color(0.42, 0.13, 0.09)
const OURO := Color(0.6, 0.42, 0.16)


static func altura(x: float, z: float, a: float, b: float) -> float:
	var h: float = clampf(a * 5.0 + b * 1.4 + 1.1, 0.4, 3.4)
	h = lerpf(0.5, h, minf(smoothstep(18.0, 28.0, Vector2(x, z - 28).length()), smoothstep(9.0, 16.0, Vector2(x, z - 54).length())))
	h = lerpf(1.0, h, maxf(smoothstep(4.5, 8.0, absf(x)), smoothstep(10.0, 17.0, absf(z + 30.0))))
	h = lerpf(1.0, h, maxf(smoothstep(21.0, 27.0, absf(x)), smoothstep(9.0, 15.0, absf(z + 45.0))))
	h = lerpf(h, maxf(16.0, 17.0 + a * 6.0 + b * 2.0), smoothstep(5.0, 8.0, absf(x)) * (1.0 - smoothstep(1.5, 5.0, absf(z + 30.0))))
	h = lerpf(1.2, h, smoothstep(17.0, 25.0, Vector2(x, z - ARENA.y).length()))
	h = lerpf(-0.8, h, smoothstep(2.6, 5.6, Vector2(x - LAGO.x, z - LAGO.y).length()))
	var fora: float = maxf(maxf(absf(x) - 46.0, z - 60.0), -87.0 - z)
	return h + smoothstep(0.0, 30.0, fora) * (10.0 + a * 13.0 + b * 4.0)


static func ponto(i: int) -> Vector3: # 0 = obelisco, 1..3 = espelhos, 4 = porta
	var p: Vector2 = ([OBELISCO] + ESPELHOS + [Vector2(0, PORTA_Z + 1.4)])[i]
	return Vector3(p.x, ALTO, p.y)


static func monta(m: Mundo) -> void:
	for c: Array in CASAS:
		_tenda(m, c[0], c[1], c[2], Mundo.TELHADOS[c[3]])
	_oasis(m)
	_templo(m)
	_avenida(m)
	_piramides(m)
	_natureza(m)


## Tenda redonda com gomos listrados.
static func _tenda(m: Mundo, x: float, z: float, giro: float, cor: Color) -> void:
	var f: Forma = m._forma()
	var creme := Color(0.96, 0.88, 0.7)
	var n: int = 16
	for i in n:
		var a: float = TAU * i / n
		var b: float = TAU * (i + 1) / n
		var c: Color = cor if i % 2 == 0 else creme
		var pa := Vector3(cos(a), 0, sin(a))
		var pb := Vector3(cos(b), 0, sin(b))
		var frente: bool = absf(angle_difference((a + b) * 0.5, -PI * 0.5)) < 0.4
		if not frente:
			_pano(f, pa * 3.1, pb * 3.1, pb * 3.0 + Vector3(0, 2.2, 0), pa * 3.0 + Vector3(0, 2.2, 0), c)
		_pano(f, pa * 3.35 + Vector3(0, 2.05, 0), pb * 3.35 + Vector3(0, 2.05, 0), pb * 1.3 + Vector3(0, 3.3, 0), pa * 1.3 + Vector3(0, 3.3, 0), c)
		_pano(f, pa * 1.3 + Vector3(0, 3.3, 0), pb * 1.3 + Vector3(0, 3.3, 0), Vector3(0, 4.7, 0), Vector3(0, 4.7, 0), c)
		f.bola(0.13, pa * 3.35 + Vector3(0, 1.98, 0), OURO, Vector3.ONE, Vector3.ZERO, Forma.METAL)
	f.cil(0.06, 0.05, 1.2, Vector3(0, 5.1, 0), Mundo.MADEIRA)
	f.bola(0.2, Vector3(0, 5.7, 0), OURO, Vector3.ONE, Vector3.ZERO, Forma.METAL)
	f.cil(2.9, 2.9, 0.08, Vector3(0, 0.05, 0), CORAL.darkened(0.2), Vector3.ZERO, Forma.FOSCO, 16)
	f.cil(0.3, 0.2, 0.4, Vector3(0, 0.9, 0.6), Color(1.0, 0.7, 0.3), Vector3.ZERO, Forma.BRILHO, 8)
	for sx: float in [-1.0, 1.0]:
		f.cil(0.1, 0.1, 2.4, Vector3(sx * 1.15, 1.1, -3.0), Mundo.MADEIRA)
		f.bola(0.5, Vector3(sx * 1.7, 0.3, -2.9), [TURQUESA, CORAL][int(sx > 0)], Vector3(1, 0.55, 1)) # almofadas
	var no: MeshInstance3D = f.no(m)
	no.position = Vector3(x, Mundo.altura(x, z), z)
	no.rotation_degrees.y = giro
	m._cilindro(x, z, 3.1, 5.0)


static func _pano(f: Forma, a: Vector3, b: Vector3, c: Vector3, d: Vector3, cor: Color) -> void:
	var v := PackedVector3Array([a, b, c, d, a, b, c, d])
	var n: Vector3 = (c - a).cross(b - a).normalized()
	if n.dot(Vector3((a.x + c.x), 1.0, (a.z + c.z))) < 0.0:
		n = -n
	f._poe([v, PackedVector3Array([n, n, n, n, n, n, n, n]), PackedInt32Array([0, 1, 2, 0, 2, 3, 6, 5, 4, 7, 6, 4])], Transform3D.IDENTITY, cor, Forma.FOSCO)


static func _oasis(m: Mundo) -> void:
	Neve.fogueira(m, PRACA)
	var p := PlaneMesh.new()
	p.size = Vector2(12, 12)
	var mat := ShaderMaterial.new()
	mat.shader = load("res://assets/shaders/agua.gdshader") as Shader
	var agua := MeshInstance3D.new()
	agua.mesh = p
	agua.material_override = mat
	agua.position = Vector3(LAGO.x, 0.02, LAGO.y)
	agua.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.add_child(agua)
	var f: Forma = m._forma()
	# obelisco com o cristal que junta o sol
	var y: float = Mundo.altura(OBELISCO.x, OBELISCO.y)
	var o := Vector3(OBELISCO.x, y, OBELISCO.y)
	f.caixa(Vector3(2.2, 0.6, 2.2), o + Vector3(0, 0.25, 0), AREIA.darkened(0.12))
	f.cil(0.72, 0.46, ALTO - y - 1.1, o + Vector3(0, 0.5 + (ALTO - y - 1.1) * 0.5, 0), AREIA, Vector3(0, 45, 0), Forma.FOSCO, 4)
	for k in 3:
		f.cil(0.68 - k * 0.07, 0.67 - k * 0.07, 0.16, o + Vector3(0, 1.4 + k * 0.95, 0), [TURQUESA, CORAL, OURO][k], Vector3(0, 45, 0), Forma.FOSCO, 4)
	var c := Vector3(OBELISCO.x, ALTO, OBELISCO.y)
	f.cil(0.0, 0.42, 0.45, c - Vector3(0, 0.22, 0), Color(1.0, 0.86, 0.45), Vector3.ZERO, Forma.BRILHO, 6)
	f.cil(0.42, 0.0, 0.7, c + Vector3(0, 0.35, 0), Color(1.0, 0.92, 0.6), Vector3.ZERO, Forma.BRILHO, 6)
	m._cilindro(OBELISCO.x, OBELISCO.y, 1.1, 40.0)
	# varais de bandeirinhas e potes
	for v: Array in [[Vector3(-8.5, 0, 36.5), Vector3(8.8, 0, 36.5)], [Vector3(-8.5, 0, 17.5), Vector3(3.4, 0, 16.2)]]:
		var a: Vector3 = v[0]
		var b: Vector3 = v[1]
		for q: Vector3 in [a, b]:
			f.cil(0.13, 0.09, 5.6, q + Vector3(0, 3.1, 0), Mundo.MADEIRA)
			f.bola(0.2, q + Vector3(0, 6.0, 0), OURO, Vector3.ONE, Vector3.ZERO, Forma.METAL)
			m._cilindro(q.x, q.z, 0.2)
		var ant: Vector3 = a + Vector3(0, 5.8, 0)
		for i in 13:
			var k: float = (i + 1) / 13.0
			var pt: Vector3 = a.lerp(b, k) + Vector3(0, 5.8 - 0.8 * sin(k * PI), 0)
			f.osso(ant, pt, 0.02, 0.02, Color(0.4, 0.3, 0.2))
			_pano(f, ant, pt, ant.lerp(pt, 0.5) - Vector3(0, 0.6, 0), ant.lerp(pt, 0.5) - Vector3(0, 0.6, 0), [CORAL, OURO, TURQUESA, Color(0.55, 0.3, 0.7)][i % 4])
			ant = pt
	for q: Array in [[-9.0, 33.0, 0], [-9.7, 32.2, 1], [9.8, 32.0, 2], [10.4, 31.2, 0], [9.5, 25.0, 1], [-7.5, 20.0, 2]]:
		_pote(f, Vector3(q[0], Mundo.altura(q[0], q[1]), q[1]), [CORAL, TURQUESA, OURO.darkened(0.1)][q[2]])
		m._cilindro(q[0], q[1], 0.4, 1.4)
	f.no(m)


static func _pote(f: Forma, p: Vector3, cor: Color) -> void:
	f.cil(0.2, 0.42, 0.5, p + Vector3(0, 0.25, 0), cor, Vector3.ZERO, Forma.FOSCO, 10)
	f.cil(0.42, 0.2, 0.38, p + Vector3(0, 0.69, 0), cor.lightened(0.15), Vector3.ZERO, Forma.FOSCO, 10)
	f.cil(0.27, 0.27, 0.1, p + Vector3(0, 0.92, 0), cor.darkened(0.2), Vector3.ZERO, Forma.FOSCO, 10)


static func _templo(m: Mundo) -> void:
	var f: Forma = m._forma()
	for sx: float in [-1.0, 1.0]:
		f.cil(4.2, 3.2, 12.0, Vector3(sx * 7.4, 7.0, PORTA_Z), AREIA, Vector3(0, 45, 0), Forma.FOSCO, 4)
		f.caixa(Vector3(5.6, 0.7, 5.6), Vector3(sx * 7.4, 13.2, PORTA_Z), AREIA.lightened(0.1), Vector3.ZERO, 0.15)
		for k in 3: # faixas pintadas
			f.cil(4.13 - k * 0.24, 4.05 - k * 0.24, 0.5, Vector3(sx * 7.4, 2.6 + k * 3.0, PORTA_Z), [TURQUESA, CORAL, TURQUESA][k], Vector3(0, 45, 0), Forma.FOSCO, 4)
		for k in 2: # bandeiras
			var x: float = sx * (5.9 + k * 2.6)
			f.cil(0.1, 0.08, 9.0, Vector3(x, 12.0, PORTA_Z + 3.0), Mundo.MADEIRA)
			_pano(f, Vector3(x, 16.2, PORTA_Z + 3.0), Vector3(x, 14.4, PORTA_Z + 3.0), Vector3(x + sx * 2.0, 14.8, PORTA_Z + 3.2), Vector3(x + sx * 2.0, 15.6, PORTA_Z + 3.2), [CORAL, OURO][k])
		_esfinge(f, Vector3(sx * 5.6, 1.0, -20.5))
		m._cilindro(sx * 5.6, -20.5, 1.7, 3.0)
	f.caixa(Vector3(9.6, 1.9, 3.2), Vector3(0, 9.6, PORTA_Z), AREIA.lightened(0.06), Vector3.ZERO, 0.15)
	f.bola(0.8, Vector3(0, 9.7, PORTA_Z + 1.6), OURO, Vector3(1, 1, 0.3), Vector3.ZERO, Forma.METAL)
	for sx: float in [-1.0, 1.0]: # asas do sol
		for k in 4:
			f.osso(Vector3(sx * 0.7, 9.7, PORTA_Z + 1.7), Vector3(sx * (3.4 - k * 0.35), 10.2 - k * 0.42, PORTA_Z + 1.65), 0.16, 0.06, [TURQUESA, CORAL, OURO, TURQUESA][k])
	f.no(m)
	for sx: float in [-1.0, 1.0]:
		var b := BoxShape3D.new()
		b.size = Vector3(7.0, 40.0, 5.4)
		m._colisor(b, Transform3D(Basis.IDENTITY, Vector3(sx * 7.9, 18.0, PORTA_Z)))
	var teto := BoxShape3D.new() # o feitiço da Rainha fecha por cima
	teto.size = Vector3(12.0, 40.0, 2.0)
	m._colisor(teto, Transform3D(Basis.IDENTITY, Vector3(0, 28.6, PORTA_Z)))


## Leão deitado com pano listrado na cabeça.
static func _esfinge(f: Forma, p: Vector3) -> void:
	f.caixa(Vector3(2.4, 0.7, 4.6), p + Vector3(0, 0.3, -0.6), AREIA.darkened(0.15), Vector3.ZERO, 0.08)
	f.bola(0.85, p + Vector3(0, 1.35, -1.0), AREIA, Vector3(0.95, 0.9, 1.9))
	for sx: float in [-1.0, 1.0]:
		f.osso(p + Vector3(sx * 0.55, 0.9, 0.2), p + Vector3(sx * 0.55, 0.85, 1.5), 0.27, 0.24, AREIA)
		f.bola(0.55, p + Vector3(sx * 0.6, 1.1, -2.0), AREIA, Vector3(0.8, 1, 1.2))
	f.bola(0.6, p + Vector3(0, 2.6, 0.45), AREIA.lightened(0.08))
	f.bola(0.72, p + Vector3(0, 2.75, 0.25), TURQUESA, Vector3(1, 0.95, 0.9))
	for sx: float in [-1.0, 1.0]:
		for k in 3:
			f.caixa(Vector3(0.34, 0.3, 0.3), p + Vector3(sx * (0.62 + k * 0.06), 2.35 - k * 0.3, 0.4), [TURQUESA, OURO, TURQUESA][k], Vector3(0, 0, sx * 8), 0.05)
		f.bola(0.09, p + Vector3(sx * 0.22, 2.68, 1.0), Color(0.1, 0.08, 0.12), Vector3(1.4, 0.7, 0.4))
	f.anel(0.62, 0.76, p + Vector3(0, 2.95, 0.32), OURO, Vector3(20, 0, 0), Forma.METAL)


static func _avenida(m: Mundo) -> void:
	var f: Forma = m._forma()
	for i in 5: # colunas entre as pistas
		var z: float = -34.5 - i * 5.0
		for x: float in [-13.5, -6.5, 6.5, 13.5]:
			var quebrada: bool = (i * 3 + int(x)) % 4 == 0
			var h: float = 6.2 if not quebrada else 2.6
			f.cil(0.95, 0.95, 0.4, Vector3(x, 1.2, z), AREIA.darkened(0.12), Vector3.ZERO, Forma.FOSCO, 12)
			f.cil(0.68, 0.6, h, Vector3(x, 1.2 + h * 0.5, z), AREIA.lightened(0.05), Vector3.ZERO, Forma.FOSCO, 12)
			f.cil(0.72, 0.71, 0.45, Vector3(x, 2.4, z), CORAL if i % 2 == 0 else TURQUESA, Vector3.ZERO, Forma.FOSCO, 12)
			if not quebrada:
				f.cil(0.6, 1.15, 0.9, Vector3(x, 7.7, z), TURQUESA if i % 2 == 0 else CORAL, Vector3.ZERO, Forma.FOSCO, 12)
				f.cil(1.2, 1.2, 0.25, Vector3(x, 8.25, z), OURO, Vector3.ZERO, Forma.FOSCO, 12)
			m._cilindro(x, z, 0.95, 7.0)
	for z in PISTAS: # bocas de pedra por onde saem as bolas
		for sx: float in [-1.0, 1.0]:
			f.caixa(Vector3(3.0, 4.2, 4.4), Vector3(sx * 20.4, 2.6, z), AREIA.darkened(0.08), Vector3.ZERO, 0.15)
			f.cil(1.5, 1.5, 0.2, Vector3(sx * 18.85, 2.4, z), Color(0.1, 0.05, 0.12), Vector3(0, 0, 90), Forma.FOSCO, 14)
			f.anel(1.45, 1.8, Vector3(sx * 18.85, 2.4, z), CORAL, Vector3(0, 0, 90))
		f.caixa(Vector3(37.0, 0.08, 2.5), Vector3(0, 1.03, z), Color(0.62, 0.45, 0.36), Vector3.ZERO, 0.0) # trilho gasto
	f.no(m)


static func _piramides(m: Mundo) -> void:
	var f: Forma = m._forma()
	for p: Array in [[14.0, -250.0, 78.0, 92.0], [118.0, -205.0, 60.0, 66.0], [-128.0, -190.0, 44.0, 46.0]]:
		var c := Vector3(p[0], p[3] * 0.5 - 4.0, p[1])
		f.cil(p[2], p[2] * 0.16, float(p[3]) * 0.84, c - Vector3(0, float(p[3]) * 0.08, 0), Color(0.4, 0.27, 0.18), Vector3(0, 45 + float(p[0]) * 0.1, 0), Forma.FOSCO, 4)
		f.cil(float(p[2]) * 0.16, 0.0, float(p[3]) * 0.16, c + Vector3(0, float(p[3]) * 0.42, 0), OURO, Vector3(0, 45 + float(p[0]) * 0.1, 0), Forma.METAL, 4)
		for k in 6:
			var r: float = float(p[2]) * (1.0 - 0.14 * (k + 0.7))
			f.cil(r + 0.5, r + 0.4, 0.7, Vector3(p[0], -4.0 + float(p[3]) * 0.14 * (k + 0.7), p[1]), Color(0.26, 0.17, 0.12), Vector3(0, 45 + float(p[0]) * 0.1, 0), Forma.FOSCO, 4)
	var n: MeshInstance3D = f.no(m, false)
	for i in n.mesh.get_surface_count():
		var mat := n.mesh.surface_get_material(i).duplicate() as StandardMaterial3D
		mat.disable_fog = true
		n.set_surface_override_material(i, mat)
	# o sol parado: um relógio sem ponteiros
	var sol := Node3D.new()
	sol.position = Vector3(-14, 84, -330)
	m.add_child(sol)
	m.sol_parado = sol
	for d: Array in [[25.0, 0.0, Color(0.028, 0.014, 0.012), 1.0], [26.1, -1.0, Color(1.0, 0.42, 0.12), 1.5], [29.5, -2.0, Color(0.6, 0.16, 0.04), 0.8]]:
		var c := CylinderMesh.new()
		c.top_radius = d[0]
		c.bottom_radius = d[0]
		c.height = 0.4
		c.radial_segments = 40
		var mi := MeshInstance3D.new()
		mi.mesh = c
		mi.rotation_degrees.x = 90
		mi.position.z = d[1]
		mi.material_override = Mundo.luz(d[2], d[3])
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		sol.add_child(mi)
	f = Forma.new()
	for i in 12:
		var a: float = TAU * i / 12.0
		f.caixa(Vector3(1.6, 5.0 if i % 3 == 0 else 3.0, 0.4), Vector3(sin(a) * 19.5, cos(a) * 19.5, 0.8), Color(0.75, 0.32, 0.12), Vector3(0, 0, -rad_to_deg(a)), 0.0, Forma.BRILHO)
	f.no(sol, false)


static func _livre(m: Mundo, p: Vector2, folga: float, trilha: float = 4.4) -> bool:
	if Mundo.perto_caminho(p) < trilha or p.distance_to(PRACA) < 10.0 + folga or p.distance_to(ARENA) < 17.0 + folga:
		return false
	if (absf(p.x) < 24.0 and p.y < -24.0 and p.y > -57.0) or p.distance_to(LAGO) < 4.4 + folga * 0.3:
		return false
	for i in 4: # nada na frente da luz
		var a: Vector3 = ponto(i)
		var b: Vector3 = ponto(i + 1)
		if p.distance_to(Geometry2D.get_closest_point_to_segment(p, Vector2(a.x, a.z), Vector2(b.x, b.z))) < 1.4 + folga or p.distance_to(Vector2(b.x, b.z)) < 4.0 + folga:
			return false
	for o in m.obstaculos:
		if p.distance_to(Vector2(o.x, o.y)) < o.z + folga:
			return false
	return true


static func _natureza(m: Mundo) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 91
	var palmas: Array[Transform3D] = []
	var longe: Array[Transform3D] = []
	for i in 1500:
		if palmas.size() >= 46 and longe.size() >= 40:
			break
		var lago: bool = i < 260
		var p := LAGO + Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(5.0, 11.0) if lago else Vector2(rng.randf_range(-70, 70), rng.randf_range(-100, 86))
		var jogavel: bool = Mundo.LIMITE.grow(3.0).has_point(p)
		var y: float = Mundo.altura(p.x, p.y)
		if y < 0.15 or y > 12.0 or not _livre(m, p, 1.9) or (jogavel and palmas.size() >= (16 if lago else 46)) or (not jogavel and longe.size() >= 40):
			continue
		var h: float = rng.randf_range(5.0, 8.0)
		var xf := Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * h * 0.13), Vector3(p.x, y - 0.15, p.y))
		if jogavel:
			palmas.append(xf)
			m._cilindro(p.x, p.y, h * 0.07)
		else:
			longe.append(xf)
	m._copias(Mundo.velha(true, "palmeira"), null, palmas, [], 0.0, true)
	m._copias(Mundo.velha(true, "palmeira"), null, longe, [], 0.0, false)
	# capim em volta da água e tufos secos nas dunas
	var tufos: Array[Transform3D] = []
	var cores: Array[Color] = []
	for i in 260:
		var p := LAGO + Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(3.9, 7.5)
		var y: float = Mundo.altura(p.x, p.y)
		if y > -0.2:
			tufos.append(Mundo._solta(Vector3(p.x, y - 0.06, p.y), rng.randf_range(0.6, 1.4), rng))
			cores.append(Color(0.25, 0.6, 0.2).lerp(Color(0.6, 0.78, 0.25), rng.randf()))
	var mat: ShaderMaterial = Mundo._folha("capim", 0.16, 1.9)
	m._copias(Mundo._tufo(), mat, tufos, cores, 60.0, false)
	for bz in 4:
		tufos = []
		cores = []
		for i in 90:
			var p := Vector2(rng.randf_range(-42, 42), 50 - bz * 34 - rng.randf() * 34.0)
			var y: float = Mundo.altura(p.x, p.y)
			if y < 6.0 and _livre(m, p, 0.2, 2.8):
				tufos.append(Mundo._solta(Vector3(p.x, y - 0.06, p.y), rng.randf_range(0.4, 0.8), rng))
				cores.append(Color(0.78, 0.68, 0.32).lerp(Color(0.55, 0.62, 0.3), rng.randf()))
		m._copias(Mundo._tufo(), mat, tufos, cores, 60.0, false)
	var f: Forma = m._forma()
	for i in 84:
		var p := Vector2(rng.randf_range(-42, 42), rng.randf_range(-82, 56))
		var c: Vector3 = Mundo.no_chao(p.x, p.y)
		if c.y > 6.0 or c.y < 0.2 or not _livre(m, p, 0.9):
			continue
		var t: float = snappedf(rng.randf_range(0.5, 1.3), 0.2)
		match i % 4:
			0, 1:
				f.pedra(i % 3, Vector3.ONE * t, c + Vector3(0, t * 0.15, 0), Color(0.8, 0.55, 0.38), Vector3(0, rng.randf() * 360.0, 0))
				m._cilindro(p.x, p.y, t * 0.85, 2.0)
			2: # coluna caída
				f.cil(0.55, 0.5, 2.4, c + Vector3(0, 0.45, 0), AREIA.lightened(0.05), Vector3(88, rng.randf() * 360.0, 0), Forma.FOSCO, 10)
				m._cilindro(p.x, p.y, 1.0, 1.6)
			3: # flor do deserto
				for k in 6:
					f.osso(c, c + Vector3(cos(k * 1.05) * 0.7, 0.55, sin(k * 1.05) * 0.7) * t, 0.13 * t, 0.02, Color(0.3, 0.62, 0.42))
				f.osso(c, c + Vector3(0, 1.3 * t, 0), 0.05, 0.05, Color(0.4, 0.55, 0.3))
				f.bola(0.22 * t, c + Vector3(0, 1.4 * t, 0), [Color(1.0, 0.35, 0.45), Color(1.0, 0.65, 0.2)][int(i / 4) % 2])
	f.no(m)
