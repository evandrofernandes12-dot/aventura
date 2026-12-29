class_name Vale
extends RefCounted
## Vale dos Dentes: acampamento, selva com ninhos, muralha de pedra, rio de lava e a arena do Rei Dentada.

const CAMINHO: Array[Vector2] = [Vector2(0, 58), Vector2(0, 38), Vector2(-4, 30), Vector2(-3, 18), Vector2(5, 4), Vector2(-2, -12), Vector2(0, -26), Vector2(0, -38), Vector2(0, -68)]
const PRACA := Vector2(0, 28)
const ARENA := Vector2(0, -68)
const CASAS: Array = [[-13.5, 34.0, -80.0, 2], [14.0, 35.0, 80.0, 0], [-13.5, 20.5, -112.0, 4]]
const NINHOS: Array[Vector2] = [Vector2(-20, 2), Vector2(20, -4), Vector2(-13, -17)]
const TOCA := Vector2(10.5, 20.5) # onde mora a Trovoada
const MURO_Z: float = -27.0
const LAVA_Y: float = -0.7
const OSSO := Color(0.93, 0.88, 0.76)


static func lava(x: float) -> float:
	return -46.0 + sin(x * 0.08) * 1.5


static func altura(x: float, z: float, a: float, b: float) -> float:
	var h: float = maxf(a * 6.0 + b * 1.5 + 1.0, 0.3)
	h = lerpf(0.45, h, minf(smoothstep(17.0, 28.0, Vector2(x, z - 28).length()), smoothstep(9.0, 16.0, Vector2(x, z - 54).length())))
	var lado: float = smoothstep(4.5, 8.0, absf(x))
	h = lerpf(1.0, h, maxf(lado, smoothstep(10.0, 17.0, absf(z + 30.0))))
	h = lerpf(h, 15.0 + a * 8.0 + b * 3.0, lado * (1.0 - smoothstep(3.0, 8.5, absf(z + 30.0)))) # paredão que fecha o vale
	h = lerpf(2.0, h, smoothstep(17.0, 26.0, Vector2(x - ARENA.x, z - ARENA.y).length()))
	var fora: float = maxf(maxf(absf(x) - 46.0, z - 60.0), -86.0 - z)
	h += smoothstep(0.0, 24.0, fora) * (24.0 + a * 20.0 + b * 9.0)
	return lerpf(h, -3.0, 1.0 - smoothstep(3.0, 5.2, absf(z - lava(x))))


static func monta(m: Mundo) -> void:
	for c: Array in CASAS:
		_cabana(m, c[0], c[1], c[2], Mundo.TELHADOS[c[3]])
	_acampamento(m)
	_ninhos(m)
	_lava(m)
	_vulcao(m)
	_selva(m)
	m.abre_portal(Mundo.no_chao(0, 58), "volta_norte", "MONTANHAS DO NORTE")


static func _cabana(m: Mundo, x: float, z: float, giro: float, cor: Color) -> void:
	var f: Forma = m._forma()
	var couro := Color(0.74, 0.52, 0.33)
	f.cil(2.9, 0.55, 3.5, Vector3(0, 1.7, 0), couro, Vector3.ZERO, Forma.FOSCO, 9)
	f.cil(2.98, 2.55, 0.5, Vector3(0, 0.25, 0), cor, Vector3.ZERO, Forma.FOSCO, 9)
	f.cil(1.75, 1.45, 0.36, Vector3(0, 1.95, 0), cor, Vector3.ZERO, Forma.FOSCO, 9)
	for i in 9: # presas gigantes seguram a cabana
		var a: float = TAU * i / 9.0 + 0.35
		if absf(angle_difference(a, -PI * 0.5)) < 0.45:
			continue
		var d := Vector3(cos(a), 0, sin(a))
		f.osso(d * 3.15, d * 2.2 + Vector3(0, 1.9, 0), 0.19, 0.15, OSSO)
		f.osso(d * 2.2 + Vector3(0, 1.9, 0), d * 0.35 + Vector3(0, 4.3, 0), 0.15, 0.05, OSSO)
	f.caixa(Vector3(1.5, 2.1, 0.4), Vector3(0, 1.05, -2.45), Color(0.3, 0.17, 0.1), Vector3(-20, 0, 0), 0.2)
	f.caixa(Vector3(1.1, 1.75, 0.44), Vector3(0, 0.95, -2.48), Color(1.0, 0.6, 0.25), Vector3(-20, 0, 0), 0.2, Forma.BRILHO)
	for sx: float in [-1.0, 1.0]: # duas presas na porta
		f.osso(Vector3(sx * 1.0, 0, -3.0), Vector3(sx * 1.15, 1.6, -2.9), 0.2, 0.15, OSSO)
		f.osso(Vector3(sx * 1.15, 1.6, -2.9), Vector3(sx * 0.35, 2.75, -2.6), 0.15, 0.04, OSSO)
	var n: MeshInstance3D = f.no(m)
	n.position = Vector3(x, Mundo.altura(x, z), z)
	n.rotation_degrees.y = giro
	m._cilindro(x, z, 3.0, 5.0)


static func _acampamento(m: Mundo) -> void:
	Neve.fogueira(m, PRACA)
	var f: Forma = m._forma()
	# portal de costelas na saída para a selva
	for k in 3:
		var z: float = 15.5 - k * 1.6
		for sx: float in [-1.0, 1.0]:
			var x: float = -2.6 + sx * 2.7 + k * 0.45
			var y: float = Mundo.altura(x, z)
			f.osso(Vector3(x, y - 0.2, z), Vector3(x + sx * 0.5, y + 2.2, z), 0.26, 0.22, OSSO)
			f.osso(Vector3(x + sx * 0.5, y + 2.2, z), Vector3(x - sx * 1.5, y + 4.1, z), 0.22, 0.09, OSSO)
			m._cilindro(x, z, 0.3)
	# estacas com tochas e pinturas
	for p: Vector2 in [Vector2(-5.5, 37), Vector2(5.5, 38), Vector2(7.5, 16), Vector2(-7.5, 25), Vector2(-3.6, -20), Vector2(3.6, -20), Vector2(-4, -53.5), Vector2(4, -53.5)]:
		var h: float = Mundo.altura(p.x, p.y)
		f.cil(0.15, 0.11, 2.0, Vector3(p.x, h + 0.9, p.y), Mundo.MADEIRA, Vector3(0, 0, 4), Forma.FOSCO, 7)
		f.bola(0.27, Vector3(p.x, h + 2.0, p.y), OSSO, Vector3(1, 0.85, 1.25))
		f.cil(0.17, 0.0, 0.6, Vector3(p.x, h + 2.45, p.y), Color(1, 0.6, 0.15), Vector3.ZERO, Forma.BRILHO, 6)
		m._cilindro(p.x, p.y, 0.22)
	# esqueleto antigo meio enterrado
	var c := Vector3(-27, Mundo.altura(-27, -10), -10)
	for i in 7:
		var r: float = 1.9 * sin(0.5 + i * 0.36)
		f.bola(0.3, c + Vector3(0, 2.3 - i * 0.16, i * 1.1), OSSO, Vector3(1, 1, 1.5))
		for sx: float in [-1.0, 1.0]:
			f.osso(c + Vector3(0, 2.3 - i * 0.16, i * 1.1), c + Vector3(sx * r, 1.5, i * 1.1 + 0.1), 0.14, 0.13, OSSO)
			f.osso(c + Vector3(sx * r, 1.5, i * 1.1 + 0.1), c + Vector3(sx * r * 0.8, -0.2, i * 1.1 + 0.2), 0.13, 0.07, OSSO)
	f.bola(1.0, c + Vector3(0, 1.4, -2.0), OSSO, Vector3(0.75, 0.75, 1.4))
	for sx: float in [-1.0, 1.0]:
		f.bola(0.24, c + Vector3(sx * 0.62, 1.75, -2.4), Color(0.2, 0.14, 0.14))
	m._cilindro(-27, -10, 1.8)
	m._cilindro(-27, -6.5, 1.8)
	f.no(m)


static func _ninhos(m: Mundo) -> void:
	var f: Forma = m._forma()
	for n: Vector2 in NINHOS + ([TOCA + Vector2(3.4, 1.0)] as Array[Vector2]):
		var y: float = Mundo.altura(n.x, n.y)
		for i in 16:
			var a: float = TAU * i / 16.0
			var p := Vector3(n.x + cos(a) * 1.35, y + 0.16 + 0.1 * (i % 2), n.y + sin(a) * 1.35)
			f.osso(p, p + Vector3(-sin(a) * 0.75, 0.12, cos(a) * 0.75), 0.13, 0.08, Color(0.55, 0.4, 0.2).lightened(0.12 * (i % 3)))
		f.cil(1.35, 1.2, 0.18, Vector3(n.x, y + 0.06, n.y), Color(0.7, 0.58, 0.3), Vector3.ZERO, Forma.FOSCO, 14)
	f.no(m)


static func _lava(m: Mundo) -> void:
	var p := PlaneMesh.new()
	p.size = Vector2(190, 15)
	var mat := ShaderMaterial.new()
	mat.shader = load("res://assets/shaders/lava.gdshader") as Shader
	var n := MeshInstance3D.new()
	n.mesh = p
	n.position = Vector3(0, LAVA_Y, -46)
	n.material_override = mat
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.add_child(n)
	var f: Forma = m._forma()
	for k: Array in [[-0.5, 2.9], [0.7, 0.0], [-0.4, -2.9]]: # pedras para atravessar pulando
		var z: float = lava(0) + float(k[1])
		f.cil(1.0, 1.35, 1.7, Vector3(k[0], -0.4, z), Color(0.34, 0.28, 0.34), Vector3(0, float(k[1]) * 20, 0), Forma.FOSCO, 8)
		var s := CylinderShape3D.new()
		s.radius = 1.3
		s.height = 1.7
		m._colisor(s, Transform3D(Basis.IDENTITY, Vector3(k[0], -0.4, z)))
	f.no(m)


static func _vulcao(m: Mundo) -> void:
	var c := Vector3.ZERO
	var f: Forma = m._forma()
	var roxo := Color(0.3, 0.17, 0.22)
	f.cil(72, 40, 34, c + Vector3(0, 12, 0), roxo, Vector3.ZERO, Forma.FOSCO, 13)
	f.cil(40.5, 15, 38, c + Vector3(0, 47, 0), roxo.lightened(0.05), Vector3(0, 11, 0), Forma.FOSCO, 13)
	f.cil(14, 13, 1.2, c + Vector3(0, 66.2, 0), Color(1, 0.55, 0.1), Vector3.ZERO, Forma.BRILHO, 13)
	for i in 5: # lava descendo
		var a: float = 0.5 + i * 0.56
		var d := Vector3(cos(a), 0, sin(a))
		var l := Vector3(-d.z, 0, d.x) * (3.0 if i % 2 == 0 else -4.0)
		f.osso(c + d * 14.6 + Vector3(0, 66, 0), c + d * 27.5 + l * 0.5 + Vector3(0, 47, 0), 1.5, 1.1, Color(1, 0.45, 0.08), Forma.BRILHO)
		f.osso(c + d * 27.5 + l * 0.5 + Vector3(0, 47, 0), c + d * 40.5 + l + Vector3(0, 28, 0), 1.1, 0.4, Color(1, 0.35, 0.05), Forma.BRILHO)
	for i in 7: # fumaça
		f.bola(9.0 + i * 2.6, c + Vector3(-i * 7.0 + 4.0 * sin(i * 2.0), 76 + i * 8.5, -i * 3.0), Color(0.5, 0.38, 0.45).lightened(i * 0.05), Vector3(1.25, 0.8, 1))
	var n: MeshInstance3D = f.no(m, false)
	n.position = Vector3(2, 0, -240)
	n.scale = Vector3(0.8, 0.78, 0.8)
	for i in n.mesh.get_surface_count(): # sem névoa, para aparecer inteiro de longe
		var mat := n.mesh.surface_get_material(i).duplicate() as StandardMaterial3D
		mat.disable_fog = true
		n.set_surface_override_material(i, mat)


## Folhas compridas em arco (samambaia e palmeira): `n` fitas de dois lados em volta do centro.
static func _folhas(f: Forma, base: Vector3, n: int, comp: float, sobe: float, larg: float, cor: Color) -> void:
	for i in n:
		var b := Basis(Vector3.UP, TAU * i / n + 0.2 * (i % 2))
		var lado: Vector3 = b * Vector3.RIGHT
		var p: Vector3 = base
		var ang: float = deg_to_rad(sobe - 7.0 * (i % 2))
		for k in 4:
			var q: Vector3 = p + b * Vector3(0, sin(ang), -cos(ang)) * comp * 0.25
			var w0: float = larg * [0.25, 0.5, 0.46, 0.3][k]
			var w1: float = larg * [0.5, 0.46, 0.3, 0.0][k]
			var v := PackedVector3Array([p - lado * w0, p + lado * w0, q + lado * w1, q - lado * w1])
			var nn: Vector3 = (q - p).cross(lado).normalized()
			if nn.y < 0.0:
				nn = -nn
			nn = (nn + Vector3.UP * 0.6).normalized()
			v.append_array(v.duplicate())
			f._poe([v, PackedVector3Array([nn, nn, nn, nn, nn, nn, nn, nn]), PackedInt32Array([0, 1, 2, 0, 2, 3, 6, 5, 4, 7, 6, 4])], Transform3D.IDENTITY, cor.lightened(0.08 * k).darkened(0.1 * (i % 2)), Forma.FOSCO)
			p = q
			ang -= 0.47


static func _palmeira(cocos: int = 3) -> ArrayMesh:
	var f := Forma.new()
	for i in 5:
		f.cil(0.062 - i * 0.004, 0.05 - i * 0.004, 0.22, Vector3(0.017 * i * i * 0.5, 0.09 + i * 0.2, 0), Color(0.5, 0.35, 0.22).lightened(0.05 * (i % 2)), Vector3(0, i * 20, -4.0 * i * 0.5), Forma.FOSCO, 6)
	_folhas(f, Vector3(0.15, 1.02, 0), 9, 0.62, 34.0, 0.15, Color(0.2, 0.62, 0.24))
	for i in cocos:
		f.bola(0.05, Vector3(0.15 + cos(i * 2.1) * 0.07, 0.97, sin(i * 2.1) * 0.07), Color(0.95, 0.55, 0.15))
	return f.malha()


static func _samambaia() -> ArrayMesh:
	var f := Forma.new()
	_folhas(f, Vector3.ZERO, 8, 1.3, 62.0, 0.2, Color(0.28, 0.7, 0.25))
	return f.malha()


static func _selva(m: Mundo) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 52
	var palmas: Array[Transform3D] = []
	var longe: Array[Transform3D] = []
	var troncos: Array[Transform3D] = []
	var copas: Array[Transform3D] = []
	var cores: Array[Color] = []
	var verdes: Array[Color] = [Color(0.25, 0.72, 0.28), Color(0.45, 0.82, 0.2), Color(0.12, 0.6, 0.4), Color(0.95, 0.4, 0.55), Color(0.35, 0.78, 0.25)]
	var dentro: int = 0
	for i in 3400:
		if palmas.size() + longe.size() + troncos.size() >= 200:
			break
		var p := Vector2(rng.randf_range(-72, 72), rng.randf_range(-112, 86))
		var jogavel: bool = Mundo.LIMITE.grow(3.0).has_point(p)
		var y: float = Mundo.altura(p.x, p.y)
		if (jogavel and dentro >= 72) or y > 23.0 or y < 0.2 or not _livre(m, p, 3.0):
			continue
		if jogavel and Mundo.altura(p.x, p.y + 1.5) - Mundo.altura(p.x, p.y - 1.5) > 3.0:
			continue
		var h: float = rng.randf_range(5.5, 8.5) if jogavel else rng.randf_range(7.0, 11.0)
		if i % 3 != 0:
			(palmas if jogavel else longe).append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(h, h, h)), Vector3(p.x, y - 0.15, p.y)))
		else:
			troncos.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(h * 0.075, h, h * 0.075)), Vector3(p.x, y + h * 0.62, p.y)))
			var cor: Color = verdes[rng.randi() % verdes.size()]
			for k in 4:
				var o := Vector3(rng.randf_range(-1, 1), rng.randf_range(-0.2, 0.5), rng.randf_range(-1, 1)) * h * 0.32
				copas.append(Mundo._solta(Vector3(p.x, y + h * 1.12, p.y) + o, h * rng.randf_range(0.36, 0.5), rng))
				cores.append(cor.darkened(rng.randf() * 0.2))
		if jogavel:
			dentro += 1
			m._cilindro(p.x, p.y, h * 0.07)
	m._copias(_palmeira(), null, palmas, [], 0.0, true)
	m._copias(_palmeira(0), null, longe, [], 0.0, false)
	m._copias(Mundo._tronco(), Mundo._casca(), troncos, [], 0.0, true)
	m._copias(Mundo._copa(), Mundo._folha("galho", 0.03, 2.1), copas, cores, 0.0, true)
	# capim alto, samambaias e flores enormes, em blocos
	var mat: ShaderMaterial = Mundo._folha("capim", 0.16, 1.9)
	var sam: ArrayMesh = _samambaia()
	for bx in 6:
		for bz in 9:
			var tufos: Array[Transform3D] = []
			var ct: Array[Color] = []
			var sams: Array[Transform3D] = []
			for i in 62:
				var p := Vector2(-44 + (bx + rng.randf()) * 14.7, -84 + (bz + rng.randf()) * 16.0)
				var y: float = Mundo.altura(p.x, p.y)
				if y < 0.1 or y > 9.0 or not _livre(m, p, 0.2, 2.6):
					continue
				if i % 9 == 0:
					sams.append(Mundo._solta(Vector3(p.x, y - 0.05, p.y), rng.randf_range(0.7, 1.35), rng))
				else:
					tufos.append(Mundo._solta(Vector3(p.x, y - 0.06, p.y), rng.randf_range(0.6, 1.3), rng))
					ct.append(Color(0.3, 0.62, 0.14).lerp(Color(0.62, 0.8, 0.2), rng.randf()))
			m._copias(Mundo._tufo(), mat, tufos, ct, 46.0, false)
			m._copias(sam, null, sams, [], 60.0, true)
	var f: Forma = m._forma()
	for i in 74:
		var p := Vector2(rng.randf_range(-42, 42), rng.randf_range(-82, 56))
		if not _livre(m, p, 0.8) or Mundo.altura(p.x, p.y) > 9.0 or Mundo.altura(p.x, p.y) < 0.2:
			continue
		var t: float = rng.randf_range(0.5, 1.4)
		var c: Vector3 = Mundo.no_chao(p.x, p.y)
		if i % 2 == 0: # cogumelos gigantes
			var cor: Color = [Color(0.95, 0.3, 0.3), Color(0.98, 0.6, 0.15), Color(0.6, 0.35, 0.9)][i % 3]
			f.cil(0.2 * t, 0.14 * t, 1.1 * t, c + Vector3(0, 0.5 * t, 0), Color(0.95, 0.9, 0.78), Vector3(0, 0, 5), Forma.FOSCO, 8)
			f.bola(0.62 * t, c + Vector3(-0.05, 1.05 * t, 0), cor, Vector3(1, 0.55, 1))
			for k in 5:
				f.bola(0.1 * t, c + Vector3(-0.05 + cos(k * 1.3) * 0.38 * t, 1.29 * t, sin(k * 1.3) * 0.38 * t), Color(1, 0.95, 0.85))
			m._cilindro(p.x, p.y, 0.25 * t, 2.0)
		else:
			f.pedra(i % 3, Vector3.ONE * snappedf(t, 0.2), c + Vector3(0, t * 0.15, 0), Color(0.55, 0.44, 0.42), Vector3(0, rng.randf() * 360.0, 0))
			m._cilindro(p.x, p.y, t * 0.85, 2.0)
	f.no(m)


static func _livre(m: Mundo, p: Vector2, folga: float, trilha: float = 4.8) -> bool:
	if Mundo.perto_caminho(p) < trilha or p.distance_to(PRACA) < 10.5 + folga or p.distance_to(ARENA) < 17.0 + folga or absf(p.y - lava(p.x)) < 6.5 or p.distance_to(TOCA) < 5.0 + folga:
		return false
	if absf(p.x) < 9.0 and absf(p.y + 30.0) < 9.0:
		return false
	for o in m.obstaculos:
		if p.distance_to(Vector2(o.x, o.y)) < o.z + folga:
			return false
	for n in NINHOS:
		if p.distance_to(n) < 2.6 + folga * 1.5:
			return false
	return true
