class_name Porto
extends RefCounted
## Porto Sem Volta: o cais abandonado de onde se desce para a Fossa Sombria. Quatro trechos, de noite e com temporal.
## vila dos pescadores → estaleiro → quebra-mar → farol

const ARENA := Vector2(0, -199)
const PRACA := Vector2(0, 40)
const PORTOES: Array[float] = [-32.0, -102.0, -170.0]
const COMECO: Array[float] = [44.0, -37.0, -107.0, -176.0]
const FAROL := Vector2(0, -221)
const MARE: float = -0.75
const TABUA := Color(0.33, 0.27, 0.23)
const FERRO := Color(0.24, 0.22, 0.21)

static var _r1: FastNoiseLite


static func eixo(z: float) -> float:
	return 7.0 * sin(z * 0.04) * smoothstep(34.0, 14.0, z) * smoothstep(-178.0, -150.0, z)


## Metade da largura do cais.
static func largura(z: float) -> float:
	var l: float = 14.0
	l = lerpf(l, 17.0, smoothstep(-34.0, -48.0, z))
	l = lerpf(l, 5.6, smoothstep(-100.0, -112.0, z))
	l = lerpf(l, 17.5, smoothstep(-172.0, -186.0, z) * (1.0 - smoothstep(-208.0, -217.0, z)) + 0.12 * smoothstep(-210.0, -217.0, z))
	for p in PORTOES:
		l = minf(l, lerpf(5.0, l, smoothstep(2.0, 11.0, absf(z - p))))
	return l


static func caminho() -> Array[Vector2]:
	var l: Array[Vector2] = []
	for i in 27:
		var z: float = 50.0 - i * 10.0
		l.append(Vector2(eixo(z), z))
	return l


static func altura(x: float, z: float) -> float:
	if _r1 == null:
		_r1 = FastNoiseLite.new()
		_r1.seed = 88
		_r1.frequency = 0.06
	var a: float = _r1.get_noise_2d(x, z)
	var h: float = 1.5 + 0.6 * smoothstep(20.0, 48.0, z) + a * 0.35 * smoothstep(2.0, 6.0, absf(x - eixo(z)))
	h += 0.8 * smoothstep(-174.0, -186.0, z)
	var d: float = absf(x - eixo(z)) - largura(z) - 1.0
	d = maxf(d, -228.0 - z)
	if d > 0.0:
		var serra: float = smoothstep(-26.0, 6.0, z) * (1.0 if x < 0.0 else smoothstep(14.0, 36.0, z)) # penhasco do lado da terra
		h = lerpf(lerpf(h, -6.0, smoothstep(0.0, 3.6, d)), h + smoothstep(0.0, 11.0, d) * (15.0 + a * 9.0), serra)
	return h + smoothstep(53.0, 64.0, z) * (13.0 + a * 6.0)


static func prende(j: Jogo, p: Vector3) -> Vector3:
	var l: float = largura(p.z) + 0.5
	p.x = clampf(p.x, eixo(p.z) - l, eixo(p.z) + l)
	p.z = clampf(p.z, -226.0, 52.0)
	return j.abismo.prende(p) if j.abismo != null else p


static func monta(m: Mundo) -> void:
	for b in 3:
		m._placa(-46.5, -244.5 + b * 105.0, 63, 71)
	_mar(m)
	_vila(m)
	_estaleiro(m)
	_quebramar(m)
	_farol(m)
	_luzes(m)


static func _mar(m: Mundo) -> void:
	var p := PlaneMesh.new()
	p.size = Vector2(300, 420)
	p.subdivide_width = 90
	p.subdivide_depth = 126
	var mat := ShaderMaterial.new()
	mat.shader = load("res://assets/shaders/mar_bravo.gdshader") as Shader
	p.material = mat
	var mi := MeshInstance3D.new()
	mi.mesh = p
	mi.position = Vector3(0, MARE, -110)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.add_child(mi)
	m.mar = null


static func _no(m: Mundo, f: Forma, longe: float = 85.0) -> MeshInstance3D:
	var n: MeshInstance3D = f.no(m)
	n.visibility_range_end = longe
	return n


## Barraco de tábuas tortas com telhado de zinco. `cor` da janela: acesa ou apagada.
static func _barraco(m: Mundo, dx: float, z: float, giro: float, acesa: bool, semente: int) -> void:
	var x: float = eixo(z) + dx
	var rng := RandomNumberGenerator.new()
	rng.seed = semente
	var f := Forma.new()
	var l: float = rng.randf_range(4.2, 5.4)
	var p: float = rng.randf_range(3.6, 4.4)
	var alto: float = rng.randf_range(2.7, 3.3)
	for lado in 4: # paredes, tábua por tábua
		var larg: float = l if lado % 2 == 0 else p
		var fora: float = (p if lado % 2 == 0 else l) * 0.5
		var b := Basis(Vector3.UP, lado * PI * 0.5)
		var q: int = roundi(larg / 0.36)
		for i in q:
			var u: float = -larg * 0.5 + (i + 0.5) * larg / q
			if lado == 2 and absf(u + 0.7) < 0.55:
				continue # porta
			var h: float = alto + rng.randf_range(-0.12, 0.1)
			f.caixa(Vector3(larg / q - 0.025, h, 0.09), b * Vector3(u, h * 0.5, fora + rng.randf_range(-0.02, 0.03)), TABUA.lightened(rng.randf() * 0.12), Vector3(0, lado * 90.0, rng.randf_range(-1.3, 1.3)), 0.0, Forma.CENA)
	f.caixa(Vector3(1.05, 2.1, 0.08), Vector3(0.95, 1.05, -p * 0.5 - 0.35), TABUA.darkened(0.25), Vector3(0, -38, 0), 0.0, Forma.CENA) # porta escancarada
	f.caixa(Vector3(l - 0.2, 0.05, p - 0.2), Vector3(0, 0.06, 0), Color(0.03, 0.03, 0.035))
	for i in 9: # zinco
		var u: float = -l * 0.5 - 0.3 + (i + 0.5) * (l + 0.6) / 9.0
		f.caixa(Vector3((l + 0.6) / 9.0 + 0.02, 0.05, p + 1.0), Vector3(u, alto + 0.42 + 0.03 * (i % 2), 0), Color(0.24, 0.17, 0.14).lerp(Color(0.24, 0.25, 0.26), rng.randf()), Vector3(9.0 + rng.randf_range(-1.5, 1.5), 0, 0), 0.0, Forma.METAL)
	f.caixa(Vector3(0.95, 0.8, 0.14), Vector3(-1.1 if l > 4.8 else -1.0, 1.75, -p * 0.5 - 0.01), Color(0.75, 0.4, 0.13) if acesa else Color(0.04, 0.05, 0.06), Vector3.ZERO, 0.0, Forma.BRILHO if acesa else Forma.METAL)
	for k in 2:
		f.caixa(Vector3(0.07, 0.9, 0.2), Vector3(-1.25 + k * 0.3, 1.75, -p * 0.5 - 0.03), TABUA, Vector3(0, 0, 14 - 25 * k), 0.0, Forma.CENA)
	var n: MeshInstance3D = _no(m, f)
	n.position = Vector3(x, altura(x, z) - 0.12, z)
	n.rotation_degrees = Vector3(rng.randf_range(-2, 2), giro, rng.randf_range(-2.5, 2.5))
	var s := BoxShape3D.new()
	s.size = Vector3(l + 0.2, 6.0, p + 0.2)
	m._colisor(s, Transform3D(Basis(Vector3.UP, deg_to_rad(giro)), Vector3(x, 3.0, z)))
	m.obstaculos.append(Vector3(x, z, 2.9))


static func _caixote(m: Mundo, f: Forma, x: float, z: float, t: float, giro: float, em: float = 0.0) -> void:
	var c := Vector3(x, altura(x, z) + t * 0.5 + em, z)
	f.caixa(Vector3.ONE * t, c, TABUA.lightened(0.05), Vector3(0, giro, 0), 0.03, Forma.CENA)
	var b := Basis(Vector3.UP, deg_to_rad(giro))
	for s: float in [-0.46, 0.46]:
		for q: Array in [[Vector3(1.04, 0.1, 1.04), Vector3(0, s, 0)], [Vector3(0.1, 1.0, 1.04), Vector3(s, 0, 0)]]:
			f.caixa((q[0] as Vector3) * t, c + b * ((q[1] as Vector3) * t), TABUA.lightened(0.14), Vector3(0, giro, 0), 0.0, Forma.CENA)
	if em <= 0.0:
		m._cilindro(x, z, t * 0.62, t + 0.4)


## Varal com rede de pesca rasgada.
static func _rede(m: Mundo, dx: float, z: float, giro: float) -> void:
	var x: float = eixo(z) + dx
	var f := Forma.new()
	for sx: float in [-2.2, 2.2]:
		f.osso(Vector3(sx, -0.2, 0), Vector3(sx * 1.04, 2.9, 0.1), 0.09, 0.06, TABUA.lightened(0.06), Forma.CENA)
	var fio := Color(0.2, 0.21, 0.18)
	for i in 12:
		var u: float = i / 11.0
		var sobe: float = 2.65 - 0.5 * sin(u * PI)
		f.osso(Vector3(lerpf(-2.2, 2.2, u), sobe, 0), Vector3(lerpf(-2.1, 2.1, u), 0.35 + 0.35 * sin(i * 2.7), 0.15), 0.014, 0.014, fio)
	for k in 6:
		for i in 11:
			if (i + k * 3) % 7 == 0:
				continue
			var y: Callable = func(u: float) -> float: return 2.65 - 0.5 * sin(u * PI) - k * 0.36
			f.osso(Vector3(lerpf(-2.2, 2.2, i / 11.0), y.call(i / 11.0), k * 0.02), Vector3(lerpf(-2.2, 2.2, (i + 1) / 11.0), y.call((i + 1) / 11.0), k * 0.02), 0.012, 0.012, fio)
	var n: MeshInstance3D = _no(m, f, 45.0)
	n.position = Vector3(x, altura(x, z), z)
	n.rotation_degrees.y = giro
	for sx: float in [-2.2, 2.2]:
		var o: Vector3 = n.transform * Vector3(sx, 0, 0)
		m._cilindro(o.x, o.z, 0.2)


static func _vila(m: Mundo) -> void:
	for q: Array in [[-10.0, 36.0, -105.0, true], [10.5, 31.0, 98.0, false], [-10.5, 20.0, -80.0, false], [10.0, 12.0, 80.0, true], [-9.5, 1.0, -95.0, true], [10.5, -8.0, 105.0, false], [-10.0, -20.0, -70.0, true]]:
		_barraco(m, q[0], q[1], q[2], q[3], int(q[1]) + 200)
	_rede(m, 7.5, 21.5, 80.0)
	_rede(m, -8.5, 10.5, 95.0)
	_rede(m, 8.5, 1.5, 70.0)
	var mad: ShaderMaterial = Abissal.pedra(Vector3(0.8, 0.7, 0.62), 0.7)
	for q: Array in [[11.0, 22.5, 60.0], [-11.0, -10.5, 120.0], [12.5, -19.0, 20.0]]: # barcos virados na areia
		var x: float = eixo(q[1]) + float(q[0])
		Abissal.poe(m, "navio", Vector3(x, altura(x, q[1]) + 0.1, q[1]), Vector3(6, q[2], 28), 0.24, mad, 60.0)
		m._cilindro(x, q[1], 1.5, 2.0)
	var osso: ShaderMaterial = Abissal.pedra(Vector3(0.9, 0.9, 0.85), 0.5)
	Abissal.poe(m, "ossada", Vector3(22.0, -1.0, 6.0), Vector3(0, 40, 10), 0.75, osso, 90.0)


static func _estaleiro(m: Mundo) -> void:
	var mad: ShaderMaterial = Abissal.pedra(Vector3(1.0, 0.86, 0.74), 0.7)
	for q: Array in [[-11.0, -66.0, 6.0, 1.1, 8.0], [13.0, -84.0, -160.0, 0.85, -10.0]]: # cascos no picadeiro
		var x: float = eixo(q[1]) + float(q[0])
		Abissal.poe(m, "navio", Vector3(x, altura(x, q[1]) + 0.9, q[1]), Vector3(2, q[2], q[4]), q[3], mad, 110.0)
		var d := Vector2(-sin(deg_to_rad(q[2])), -cos(deg_to_rad(q[2])))
		var f := Forma.new()
		for k in 6:
			var o: Vector2 = Vector2(x, q[1]) + d * (k - 2.5) * 3.7 * float(q[3])
			m._cilindro(o.x, o.y, (2.6 if k > 0 and k < 5 else 1.5) * float(q[3]), 7.0)
			for s: float in [-1.0, 1.0]: # escoras
				var e := Vector3(o.x + s * 3.9 * float(q[3]), 0, o.y)
				e.y = altura(e.x, e.z)
				f.osso(e, Vector3(o.x + s * 2.2, e.y + 3.4 * float(q[3]), o.y), 0.13, 0.11, TABUA.lightened(0.08), Forma.CENA)
		_no(m, f, 90.0)
	for q: Array in [[13.0, -52.0, -1.0], [-13.5, -90.0, 1.0]]: # guindastes de madeira
		var x: float = eixo(q[1]) + float(q[0])
		var c: Vector3 = Vector3(x, altura(x, q[1]), q[1])
		var s: float = q[2]
		var f := Forma.new()
		for a: Vector3 in [Vector3(-1.1, 0, -1.1), Vector3(1.1, 0, -1.1), Vector3(1.1, 0, 1.1), Vector3(-1.1, 0, 1.1)]:
			f.osso(a, Vector3(a.x * 0.2, 8.2, a.z * 0.2), 0.19, 0.14, TABUA.lightened(0.07), Forma.CENA)
		for y: float in [2.2, 4.6]:
			for g in 4:
				f.caixa(Vector3(1.9 - y * 0.18, 0.14, 0.12), Basis(Vector3.UP, g * PI * 0.5) * Vector3(0, y, 1.0 - y * 0.1), TABUA, Vector3(0, g * 90.0, 0), 0.0, Forma.CENA)
		var ponta := Vector3(s * 6.8, 10.4, 0)
		f.osso(Vector3(-s * 1.8, 7.0, 0), ponta, 0.22, 0.13, TABUA.lightened(0.1), Forma.CENA)
		f.osso(Vector3(0, 8.2, 0), Vector3(0, 10.8, 0), 0.12, 0.08, FERRO, Forma.METAL)
		f.osso(Vector3(0, 10.8, 0), ponta, 0.03, 0.03, FERRO, Forma.METAL)
		for e in 16: # corrente e gancho
			f.anel(0.07, 0.14, ponta - Vector3(0, 0.3 + e * 0.27, 0), Color(0.2, 0.14, 0.1), Vector3(90 if e % 2 == 0 else 0, 0, 90), Forma.METAL)
		var g0: Vector3 = ponta - Vector3(0, 4.7, 0)
		for k in 5:
			f.osso(g0 + Vector3(sin(k * 0.7) * 0.35, -0.35 + cos(k * 0.7) * 0.35, 0), g0 + Vector3(sin((k + 1) * 0.7) * 0.35, -0.35 + cos((k + 1) * 0.7) * 0.35, 0), 0.07, 0.06, FERRO, Forma.METAL)
		_no(m, f, 110.0).position = c
		m._cilindro(x, q[1], 1.3, 9.0)
	var f := Forma.new()
	for q: Array in [[7.5, -46.0, 1.2, 12.0, 0.0], [8.9, -46.4, 1.0, 40.0, 0.0], [7.7, -46.1, 0.9, 60.0, 1.2], [-8.0, -47.0, 1.1, 20.0, 0.0], [9.5, -70.0, 1.3, 70.0, 0.0], [10.6, -71.3, 1.0, 10.0, 0.0], [-7.0, -84.0, 1.1, 33.0, 0.0], [-4.8, -94.0, 1.0, 5.0, 0.0]]:
		_caixote(m, f, eixo(q[1]) + float(q[0]), q[1], q[2], q[3], q[4])
	for q: Array in [[-4.6, -55.0, 30.0], [5.5, -78.0, 200.0]]: # âncoras
		var x: float = eixo(q[1]) + float(q[0])
		var p := Vector3(x, altura(x, q[1]) + 0.2, q[1])
		var b := Basis(Vector3.UP, deg_to_rad(q[2]))
		f.osso(p, p + b * Vector3(0.3, 0.7, -2.6), 0.13, 0.11, FERRO, Forma.METAL)
		for s: float in [-1.0, 1.0]:
			f.osso(p, p + b * Vector3(s * 1.1, 0.5, -0.7), 0.13, 0.05, FERRO, Forma.METAL)
		f.anel(0.18, 0.28, p + b * Vector3(0.32, 0.75, -2.8), FERRO, Vector3(80, q[2], 0), Forma.METAL)
		m._cilindro(x, q[1], 0.7, 1.4)
	_no(m, f)


static func _quebramar(m: Mundo) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 71
	var mat: ShaderMaterial = Abissal.pedra(Vector3(0.36, 0.39, 0.4), 0.2)
	for b in 5: # pedras que seguram o mar, dos dois lados
		var xfs: Array[Transform3D] = []
		for i in 34:
			var z: float = -104.0 - b * 14.0 - rng.randf() * 14.0
			var s: float = -1.0 if i % 2 == 0 else 1.0
			var t: float = rng.randf_range(0.9, 2.0)
			var x: float = eixo(z) + s * (largura(z) + 0.9 + t * 0.55 + rng.randf() * 2.2)
			xfs.append(Transform3D(Basis.from_euler(Vector3(rng.randf() * 6.0, rng.randf() * 6.0, rng.randf() * 6.0)).scaled(Vector3(t, t * 0.8, t)), Vector3(x, 0.35 + rng.randf_range(-0.6, 0.5), z)))
		var f := Forma.new()
		f.pedra(b % 3, Vector3.ONE, Vector3.ZERO, Color.WHITE)
		m._copias(f.malha(), mat, xfs, [] as Array[Color], 90.0, false)
	var g := Forma.new() # frades de amarração com corrente
	for i in 9:
		var z: float = -110.0 - i * 6.6
		for s: float in [-1.0, 1.0]:
			var x: float = eixo(z) + s * (largura(z) + 0.1)
			var p := Vector3(x, altura(x, z), z)
			g.cil(0.2, 0.17, 0.7, p + Vector3(0, 0.3, 0), FERRO, Vector3.ZERO, Forma.METAL, 10)
			g.cil(0.17, 0.28, 0.18, p + Vector3(0, 0.72, 0), FERRO, Vector3.ZERO, Forma.METAL, 10)
			var z2: float = z - 6.6
			var x2: float = eixo(z2) + s * (largura(z2) + 0.1)
			var p2 := Vector3(x2, altura(x2, z2), z2)
			if (i + int(s)) % 3 == 0:
				continue
			for e in 15:
				var u: float = e / 14.0
				g.anel(0.06, 0.11, (p + Vector3(0, 0.6, 0)).lerp(p2 + Vector3(0, 0.6, 0), u) - Vector3(0, sin(u * PI) * 0.42, 0), Color(0.19, 0.13, 0.1), Vector3(90 if e % 2 == 0 else 0, 0, 90), Forma.METAL)
	_no(m, g)
	var mad: ShaderMaterial = Abissal.pedra(Vector3(0.7, 0.62, 0.56), 0.7)
	for q: Array in [[27.0, -122.0, 40.0, 34.0], [-30.0, -146.0, -60.0, -28.0]]: # naufrágios no temporal
		Abissal.poe(m, "navio", Vector3(q[0], -2.4, q[1]), Vector3(-14, q[2], q[3]), 1.25, mad, 130.0)


static func _farol(m: Mundo) -> void:
	var y: float = altura(FAROL.x, FAROL.y) - 0.4
	var c := Vector3(FAROL.x, y, FAROL.y)
	var mur: ShaderMaterial = Abissal.pedra(Vector3(0.62, 0.62, 0.6), 0.2)
	var f := Forma.new()
	f.cil(4.2, 3.9, 1.4, Vector3(0, 0.7, 0), Color.WHITE, Vector3.ZERO, Forma.CENA, 18)
	for k in 7:
		f.cil(3.3 - k * 0.2, 3.1 - k * 0.2, 3.2, Vector3(0, 2.9 + k * 3.2, 0), Color.WHITE, Vector3.ZERO, Forma.CENA, 18)
	f.cil(2.0, 2.7, 0.9, Vector3(0, 24.4, 0), Color.WHITE, Vector3.ZERO, Forma.CENA, 18)
	var n: MeshInstance3D = f.no(m)
	n.material_override = mur
	n.position = c
	f = Forma.new()
	for k in 3: # faixas gastas
		f.cil(3.13 - k * 0.4, 2.98 - k * 0.4, 2.3, Vector3(0, 6.2 + k * 6.4, 0), Color(0.24, 0.07, 0.06), Vector3.ZERO, Forma.CENA, 18)
	f.caixa(Vector3(1.5, 2.6, 0.3), Vector3(0, 2.6, 3.25), TABUA.darkened(0.2), Vector3(-3, 0, 0), 0.05, Forma.CENA)
	for k in 4:
		var a: float = k * 1.4 + 1.2
		f.caixa(Vector3(0.6, 1.1, 0.3), Vector3(sin(a) * (3.0 - k * 0.38), 7.5 + k * 4.2, cos(a) * (3.0 - k * 0.38)), Color(0.02, 0.02, 0.03), Vector3(0, rad_to_deg(a), 0), 0.02)
	for k in 14: # sacada
		var a: float = TAU * k / 14.0
		f.osso(Vector3(cos(a) * 2.6, 24.8, sin(a) * 2.6), Vector3(cos(a) * 2.6, 25.8, sin(a) * 2.6), 0.05, 0.05, FERRO, Forma.METAL)
		f.osso(Vector3(cos(a) * 1.45, 24.8, sin(a) * 1.45), Vector3(cos(a) * 1.45, 27.3, sin(a) * 1.45), 0.06, 0.06, FERRO, Forma.METAL)
	f.anel(2.52, 2.68, Vector3(0, 25.8, 0), FERRO, Vector3.ZERO, Forma.METAL)
	f.cil(1.9, 0.1, 1.7, Vector3(0, 28.1, 0), Color(0.12, 0.1, 0.1), Vector3.ZERO, Forma.METAL, 14)
	f.cil(0.6, 0.6, 1.2, Vector3(0, 26.0, 0), Color(1.0, 0.78, 0.45), Vector3.ZERO, Forma.BRILHO, 12)
	f.no(m).position = c
	m._cilindro(FAROL.x, FAROL.y, 4.1, 12.0)
	Multi.halo(m, c + Vector3(0, 26.0, 0), 13.0, Color(1.0, 0.75, 0.4), 0.5)
	var gira := Node3D.new() # o facho que varre o mar
	gira.name = "Facho"
	gira.position = c + Vector3(0, 26.0, 0)
	m.add_child(gira)
	var luz := ShaderMaterial.new()
	luz.shader = load("res://assets/shaders/farol.gdshader") as Shader
	for s: float in [-1.0, 1.0]:
		var cone := CylinderMesh.new()
		cone.top_radius = 0.5
		cone.bottom_radius = 6.5
		cone.height = 74.0
		cone.radial_segments = 20
		cone.rings = 1
		cone.cap_top = false
		cone.cap_bottom = false
		var mi := MeshInstance3D.new()
		mi.mesh = cone
		mi.material_override = luz
		mi.rotation_degrees = Vector3(90.0 * s, 0, 0)
		mi.position = Vector3(0, 0, -37.0 * s)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		gira.add_child(mi)
	var g := Forma.new() # mureta quebrada em volta do pátio
	for i in 22:
		var a: float = TAU * i / 22.0
		var x: float = cos(a) * 17.3
		var z: float = ARENA.y + sin(a) * 17.3
		if absf(x) < 5.0 or i % 5 == 0:
			continue
		var h: float = 1.0 + 0.7 * absf(sin(i * 2.1))
		g.caixa(Vector3(0.8, h, 4.2), Vector3(x, altura(x, z) + h * 0.5 - 0.15, z), Color.WHITE, Vector3(sin(i * 3.0) * 3.0, -rad_to_deg(a), 0), 0.12)
	_no(m, g).material_override = mur


## Lampiões de óleo pendurados em postes tortos.
static func _luzes(m: Mundo) -> void:
	var f := Forma.new()
	for q: Array in [[4.6, 38.0], [-4.8, 26.0], [5.0, 16.0], [-4.6, 5.0], [4.8, -4.0], [-4.6, -14.0], [4.4, -26.0], [-5.0, -40.0], [6.0, -58.0], [-4.5, -75.0], [4.8, -90.0], [-4.2, -100.0], [4.9, -118.0], [-4.9, -134.0], [4.9, -150.0], [-4.6, -165.0], [9.0, -186.0], [-9.0, -186.0], [13.0, -204.0], [-13.0, -204.0]]:
		var x: float = eixo(q[1]) + float(q[0])
		var p := Vector3(x, altura(x, q[1]), q[1])
		var s: float = -signf(q[0])
		f.osso(p - Vector3(0, 0.2, 0), p + Vector3(s * 0.15, 3.3, 0), 0.1, 0.07, TABUA.lightened(0.05), Forma.CENA)
		f.osso(p + Vector3(s * 0.13, 3.1, 0), p + Vector3(s * 0.8, 3.25, 0), 0.05, 0.04, TABUA, Forma.CENA)
		var l: Vector3 = p + Vector3(s * 0.75, 2.75, 0)
		f.osso(l + Vector3(0, 0.5, 0), l + Vector3(0, 0.22, 0), 0.012, 0.012, FERRO, Forma.METAL)
		f.cil(0.16, 0.05, 0.12, l + Vector3(0, 0.2, 0), FERRO, Vector3.ZERO, Forma.METAL, 8)
		f.cil(0.15, 0.15, 0.06, l - Vector3(0, 0.18, 0), FERRO, Vector3.ZERO, Forma.METAL, 8)
		f.cil(0.09, 0.07, 0.26, l, Color(1.0, 0.6, 0.22), Vector3.ZERO, Forma.BRILHO, 8)
		m._cilindro(x, q[1], 0.16)
		m._fogos.append(l)
		Multi.halo(m, l, 1.9, Color(1.0, 0.55, 0.2), 0.45)
	f.no(m)
