class_name Neve
extends RefCounted
## Montanhas do Norte: aldeia viking, campo de neve, ilhas com as runas, abismo e a arena do Gigante.

const CAMINHO: Array[Vector2] = [Vector2(0, 58), Vector2(0, 38), Vector2(5, 30), Vector2(3, 18), Vector2(-5, 4), Vector2(3, -12), Vector2(0, -25), Vector2(0, -44), Vector2(0, -66)]
const PRACA := Vector2(0, 29)
const ARENA := Vector2(0, -66)
const CASAS: Array = [[-14.0, 34.0, -80.0, 0], [14.5, 33.0, 82.0, 1], [-13.5, 20.0, -118.0, 4]]
const ILHAS: Array[Vector3] = [Vector3(-19, 5.0, 2), Vector3(21, 6.2, -5), Vector3(-13, 7.4, -17)] # y = altura acima do chão
const GELO := Color(0.62, 0.85, 1.0)
const BRANCO := Color(0.93, 0.96, 1.0)


static func abismo(x: float) -> float:
	return -34.0 + sin(x * 0.06) * 2.0


static func altura(x: float, z: float, a: float, b: float) -> float:
	var h: float = maxf(a * 6.5 + b * 1.6 + 1.2, 0.3)
	h = lerpf(0.4, h, minf(smoothstep(17.0, 28.0, Vector2(x, z - 28).length()), smoothstep(9.0, 16.0, Vector2(x, z - 54).length())))
	h = lerpf(1.2, h, smoothstep(5.0, 12.0, Vector2(x * 0.5, z + 26).length()))
	h = lerpf(2.0, h, smoothstep(17.0, 26.0, Vector2(x - ARENA.x, z - ARENA.y).length()))
	var fora: float = maxf(maxf(absf(x) - 46.0, z - 60.0), -85.0 - z)
	h += smoothstep(0.0, 24.0, fora) * (27.0 + a * 24.0 + b * 10.0)
	return lerpf(h, -14.0, 1.0 - smoothstep(6.0, 8.4, absf(z - abismo(x))))


static func ilha(i: int) -> Vector3:
	return Vector3(ILHAS[i].x, Mundo.altura(ILHAS[i].x, ILHAS[i].z) + ILHAS[i].y, ILHAS[i].z)


static func monta(m: Mundo) -> void:
	for c: Array in CASAS:
		_casa(m, c[0], c[1], c[2], Mundo.TELHADOS[c[3]])
	_aldeia(m)
	_ilhas(m)
	_abismo(m)
	_natureza(m)
	m.abre_portal(Mundo.no_chao(0, 58), "volta", "VILA DO PRESENTE")


static func _casa(m: Mundo, x: float, z: float, giro: float, cor: Color) -> void:
	var f: Forma = m._forma()
	var tora := Color(0.46, 0.3, 0.2)
	f.caixa(Vector3(5.4, 0.7, 8.4), Vector3(0, 0.2, 0), Mundo.PEDRA, Vector3.ZERO, 0.12)
	for i in 5: # paredes de toras
		for sx: float in [-1.0, 1.0]:
			f.cil(0.24, 0.24, 8.0, Vector3(sx * 2.3, 0.75 + i * 0.42, 0), tora.darkened(0.08 * (i % 2)), Vector3(90, 0, 0), Forma.FOSCO, 7)
		for sz: float in [-1.0, 1.0]:
			f.cil(0.24, 0.24, 5.1, Vector3(0, 0.75 + i * 0.42, sz * 3.7), tora.darkened(0.08 * ((i + 1) % 2)), Vector3(0, 0, 90), Forma.FOSCO, 7)
	for sz: float in [-1.0, 1.0]:
		f.prisma(Vector3(4.9, 3.0, 0.3), Vector3(0, 4.2, sz * 3.55), tora.lightened(0.08))
		for sx: float in [-1.0, 1.0]: # pontas cruzadas em forma de dragão
			f.caixa(Vector3(0.24, 5.0, 0.24), Vector3(sx * 1.35, 4.2, sz * 4.45), cor, Vector3(0, 0, sx * 42), 0.05)
			f.osso(Vector3(-sx * 0.35, 6.1, sz * 4.45), Vector3(-sx * 0.75, 6.75, sz * 4.8), 0.16, 0.05, cor.lightened(0.15))
	for sx: float in [-1.0, 1.0]:
		f.caixa(Vector3(4.6, 0.2, 9.0), Vector3(sx * 1.55, 4.25, 0), tora.darkened(0.25), Vector3(0, 0, -sx * 48), 0.04)
		f.caixa(Vector3(4.2, 0.34, 9.1), Vector3(sx * 1.55, 4.47, 0), Mundo.PEDRA.lerp(BRANCO, 0.95), Vector3(0, 0, -sx * 48), 0.12)
		for k in 5: # escudos pintados na lateral
			f.cil(0.48, 0.48, 0.12, Vector3(sx * 2.62, 1.75, -3.0 + k * 1.5), cor if k % 2 == 0 else Color(0.92, 0.85, 0.7), Vector3(0, 0, 90), Forma.FOSCO, 14)
			f.bola(0.14, Vector3(sx * 2.7, 1.75, -3.0 + k * 1.5), Boneco.LATAO, Vector3.ONE, Vector3.ZERO, Forma.METAL)
	f.caixa(Vector3(1.6, 2.2, 0.3), Vector3(0, 1.5, -3.9), tora.darkened(0.4), Vector3.ZERO, 0.08)
	f.caixa(Vector3(1.2, 1.9, 0.36), Vector3(0, 1.4, -3.92), Color(0.98, 0.62, 0.28), Vector3.ZERO, 0.05, Forma.BRILHO)
	var n: MeshInstance3D = f.no(m)
	n.position = Vector3(x, Mundo.altura(x, z), z)
	n.rotation_degrees.y = giro
	var b := BoxShape3D.new()
	b.size = Vector3(5.4, 7.0, 8.2)
	m._colisor(b, Transform3D(Basis(Vector3.UP, deg_to_rad(giro)), Vector3(x, 3.0, z)))
	m.obstaculos.append(Vector3(x, z, 4.4))


static func fogueira(m: Mundo, praca: Vector2) -> void:
	var y: float = Mundo.altura(praca.x, praca.y)
	var f: Forma = m._forma()
	# fogueira
	for i in 10:
		var a: float = TAU * i / 10.0
		f.pedra(i % 3, Vector3.ONE * 0.32, Vector3(cos(a) * 1.35, y + 0.12, praca.y + sin(a) * 1.35), Mundo.PEDRA)
	for i in 5:
		var a: float = TAU * i / 5.0
		f.osso(Vector3(cos(a) * 0.95, y + 0.1, praca.y + sin(a) * 0.95), Vector3(-cos(a) * 0.1, y + 0.95, praca.y - sin(a) * 0.1), 0.13, 0.1, Mundo.MADEIRA)
	for i in 6:
		var a: float = i * 2.4
		f.cil(0.32, 0.0, 1.2 + 0.4 * (i % 3), Vector3(cos(a) * 0.3, y + 0.8, praca.y + sin(a) * 0.3), [Color(1, 0.45, 0.1), Color(1, 0.75, 0.2)][i % 2], Vector3(sin(a) * 10, 0, cos(a) * 10), Forma.BRILHO, 6)
	m._cilindro(praca.x, praca.y, 1.5, 2.0)
	f.no(m)


static func _aldeia(m: Mundo) -> void:
	fogueira(m, PRACA)
	var f: Forma = m._forma()
	# barco viking encalhado, veio pela fenda
	var c := Vector3(24, Mundo.altura(24, 19) + 0.2, 19)
	for i in 9:
		var t: float = i / 8.0
		var larg: float = sin(t * PI) * 1.5 + 0.12
		var sobe: float = pow(absf(t - 0.5) * 2.0, 3.0) * 1.9
		for k in 3:
			for sx: float in [-1.0, 1.0]:
				f.caixa(Vector3(0.14, 0.5, 1.35), c + Vector3(sx * (larg * (0.55 + k * 0.22)), 0.4 + k * 0.42 + sobe, -5.0 + i * 1.25), Mundo.MADEIRA.lightened(0.05 * k), Vector3(0, 0, sx * -24), 0.0)
	f.osso(c + Vector3(0, 1.9, -5.3), c + Vector3(0, 3.7, -6.2), 0.24, 0.17, Mundo.MADEIRA.darkened(0.1))
	f.bola(0.34, c + Vector3(0, 3.8, -6.5), Mundo.MADEIRA, Vector3(0.75, 0.8, 1.5))
	f.cil(0.13, 0.1, 6.0, c + Vector3(0, 3.0, 0), Mundo.MADEIRA)
	for i in 6:
		f.caixa(Vector3(0.62, 2.9, 0.08), c + Vector3(-1.55 + i * 0.62, 4.3, -0.15 - 0.16 * sin(i * 0.63)), Color(0.8, 0.18, 0.2) if i % 2 == 0 else Color(0.95, 0.92, 0.85), Vector3.ZERO, 0.0)
	m._cilindro(24, 19, 2.2)
	m._cilindro(24, 15.5, 1.6)
	m._cilindro(24, 22.5, 1.6)
	# placas de madeira e tochas
	for p: Vector2 in [Vector2(-4.5, 23), Vector2(6.5, 23), Vector2(-5.5, 36), Vector2(5.0, 37), Vector2(-3.5, -24), Vector2(3.5, -24), Vector2(-4, -46), Vector2(4, -46)]:
		var h: float = Mundo.altura(p.x, p.y)
		f.cil(0.1, 0.13, 1.9, Vector3(p.x, h + 0.9, p.y), Mundo.MADEIRA, Vector3.ZERO, Forma.FOSCO, 7)
		f.cil(0.13, 0.24, 0.3, Vector3(p.x, h + 1.95, p.y), Color(0.25, 0.25, 0.32), Vector3.ZERO, Forma.FOSCO, 7)
		f.cil(0.18, 0.0, 0.6, Vector3(p.x, h + 2.35, p.y), Color(1, 0.6, 0.15), Vector3.ZERO, Forma.BRILHO, 6)
		m._cilindro(p.x, p.y, 0.2)
	f.no(m)


static func _ilhas(m: Mundo) -> void:
	var f: Forma = m._forma()
	for i in ILHAS.size():
		var c: Vector3 = ilha(i)
		f.cil(0.5, 3.0, 3.2, c - Vector3(0, 2.0, 0), Color(0.42, 0.46, 0.62), Vector3(0, i * 25, 0), Forma.FOSCO, 9)
		f.cil(3.05, 2.85, 0.45, c - Vector3(0, 0.22, 0), BRANCO, Vector3(0, i * 25, 0), Forma.FOSCO, 9)
		for k in 6:
			var a: float = k * 1.05 + i
			f.cil(0.0, 0.17, 0.9 + 0.5 * (k % 3), c + Vector3(cos(a) * 2.5, -0.95, sin(a) * 2.5), GELO, Vector3.ZERO, Forma.METAL, 5)
		var s := CylinderShape3D.new()
		s.radius = 2.9
		s.height = 0.6
		m._colisor(s, Transform3D(Basis.IDENTITY, c - Vector3(0, 0.3, 0)))
	f.no(m)


static func _abismo(m: Mundo) -> void:
	var p := PlaneMesh.new() # névoa azul no fundo
	p.size = Vector2(190, 26)
	var n := MeshInstance3D.new()
	n.mesh = p
	n.position = Vector3(0, -8.5, -34)
	n.material_override = Mundo.luz(Color(0.25, 0.5, 0.95), 0.8, 0.5)
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.add_child(n)
	var f: Forma = m._forma()
	for lado: float in [-1.0, 1.0]: # restos da ponte
		var z: float = -34.0 + lado * 8.6
		for sx: float in [-1.5, 1.5]:
			f.caixa(Vector3(0.36, 2.4, 0.36), Vector3(sx, Mundo.altura(sx, z) + 0.9, z), Mundo.MADEIRA, Vector3(lado * 6, 0, sx * 4), 0.06)
		for k in 3:
			f.caixa(Vector3(2.8, 0.16, 0.5), Vector3(0, 1.1 - k * k * 0.22, z - lado * (0.3 + k * 0.6)), Mundo.MADEIRA.lightened(0.1), Vector3(lado * k * 13, 0, k * 5), 0.03)
	f.no(m)


static func _pinheiro() -> ArrayMesh:
	var f := Forma.new()
	f.cil(0.1, 0.07, 0.35, Vector3(0, 0.12, 0), Color(0.42, 0.28, 0.2), Vector3.ZERO, Forma.FOSCO, 6)
	for i in 4:
		var r: float = 0.34 - i * 0.075
		var y: float = 0.36 + i * 0.19
		f.cil(r, r * 0.25, 0.3, Vector3(0, y, 0), Color(0.16, 0.42, 0.36).lightened(0.04 * i), Vector3(0, i * 20, 0), Forma.FOSCO, 8)
		f.cil(r * 0.82, 0.02, 0.2, Vector3(0, y + 0.09, 0), BRANCO, Vector3(0, i * 20 + 10, 0), Forma.FOSCO, 8)
	return f.malha()


static func _natureza(m: Mundo) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 31
	var xfs: Array[Transform3D] = []
	var dentro: int = 0
	var tenta: int = 0
	while xfs.size() < 210 and tenta < 4000:
		tenta += 1
		var p := Vector2(rng.randf_range(-74, 74), rng.randf_range(-112, 86))
		var jogavel: bool = Mundo.LIMITE.grow(3.0).has_point(p)
		if (jogavel and dentro >= 70) or Mundo.perto_caminho(p) < 4.6 or p.distance_to(PRACA) < 14.0 or p.distance_to(ARENA) < 20.0 or absf(p.y - abismo(p.x)) < 11.0 or p.distance_to(Vector2(24, 19)) < 8.0:
			continue
		var y: float = Mundo.altura(p.x, p.y)
		var livre: bool = y < 24.0
		for o in m.obstaculos:
			livre = livre and p.distance_to(Vector2(o.x, o.y)) > o.z + 3.0
		for i in ILHAS:
			livre = livre and p.distance_to(Vector2(i.x, i.z)) > 6.5
		for s in Jogo.SOMBRAS_NORTE:
			livre = livre and p.distance_to(Vector2(s.x, s.z)) > 6.0
		if not livre:
			continue
		var h: float = rng.randf_range(4.5, 7.5) if jogavel else rng.randf_range(6.0, 11.0)
		xfs.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(h, h, h)), Vector3(p.x, y - 0.1, p.y)))
		if jogavel:
			dentro += 1
			m._cilindro(p.x, p.y, h * 0.09)
	m._copias(_pinheiro(), null, xfs, [], 0.0, true)
	var f: Forma = m._forma()
	for i in 60:
		var p := Vector2(rng.randf_range(-42, 42), rng.randf_range(-82, 56))
		if Mundo.perto_caminho(p) < 3.6 or p.distance_to(ARENA) < 18.0 or p.distance_to(PRACA) < 12.0 or absf(p.y - abismo(p.x)) < 9.5:
			continue
		var t: float = rng.randf_range(0.3, 1.3)
		var c: Vector3 = Mundo.no_chao(p.x, p.y)
		if i % 3 == 0: # cristais de gelo
			for k in 4:
				f.cil(0.2 * t, 0.0, (1.2 + 0.5 * (k % 2)) * t, c + Vector3(cos(k * 1.6) * 0.3 * t, 0.5 * t, sin(k * 1.6) * 0.3 * t), GELO.lerp(Boneco.VIOLETA, 0.12 * k), Vector3(sin(k * 1.6) * 22, 0, -cos(k * 1.6) * 22), Forma.METAL, 5)
		else:
			f.pedra(i % 3, Vector3.ONE * snappedf(t, 0.2), c + Vector3(0, t * 0.15, 0), Color(0.42, 0.46, 0.6), Vector3(0, rng.randf() * 360.0, 0))
			f.pedra(i % 3, Vector3(0.86, 0.4, 0.86) * snappedf(t, 0.2), c + Vector3(0, t * 0.62, 0), BRANCO)
		if t > 0.65:
			m._cilindro(p.x, p.y, t * 0.85, 2.0)
	f.no(m)


## Neve caindo em volta da câmera.
static func flocos() -> CPUParticles3D:
	var p := CPUParticles3D.new()
	var s := SphereMesh.new()
	s.radius = 0.035
	s.height = 0.07
	s.radial_segments = 5
	s.rings = 2
	s.material = Mundo.luz(Color.WHITE, 1.0)
	p.mesh = s
	p.amount = 150
	p.lifetime = 5.0
	p.preprocess = 5.0
	p.local_coords = false
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(10, 1, 10)
	p.direction = Vector3(0.4, -1, 0.1)
	p.spread = 12.0
	p.initial_velocity_min = 1.6
	p.initial_velocity_max = 2.8
	p.gravity = Vector3.ZERO
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return p
