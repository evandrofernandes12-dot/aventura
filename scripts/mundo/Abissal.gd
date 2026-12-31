class_name Abissal
extends RefCounted
## A Fossa Afogada: um vale comprido no fundo do mar, em seis partes. O chão é uma fórmula, como nas outras épocas.
## recife morto → floresta de algas → cemitério de navios → cidade afundada → fossa → covil do Kraken

const ARENA := Vector2(0, -376)
const COVIL := Vector2(0, -391) # onde o Kraken fica
const PRACA := Vector2(0, 40)
const TOPO: float = 15.0 # até onde dá para nadar acima do chão
const PORTOES: Array[float] = [-50.0, -130.0, -212.0, -290.0, -346.0] # um no fim de cada parte
const COMECO: Array[float] = [44.0, -56.0, -137.0, -222.0, -297.0, -351.0]
const RESPIROS: Array = [[5, 34], [-7, 6], [8, -26], [-3, -58], [9, -84], [-10, -110], [3, -138], [-14, -166], [12, -190], [-2, -220], [16, -246], [-15, -266], [0, -298], [-2, -328], [3, -350], [-14, -366], [14, -368]] # afastado do meio, z
const AMURO := Color(0.6, 0.95, 0.9)

static var _r1: FastNoiseLite
static var _r2: FastNoiseLite
static var _malhas: Dictionary = {}


static func eixo(z: float) -> float:
	var solto: float = smoothstep(30.0, 10.0, z) * smoothstep(-340.0, -312.0, z) * (1.0 - smoothstep(-205.0, -225.0, z) * smoothstep(-300.0, -280.0, z))
	return (12.0 * sin(z * 0.032) + 5.0 * sin(z * 0.071 + 1.0)) * solto


## Metade da largura do vale.
static func largura(z: float) -> float:
	var l: float = 15.0
	l = lerpf(l, 18.0, smoothstep(-52.0, -66.0, z))
	l = lerpf(l, 25.0, smoothstep(-132.0, -150.0, z))
	l = lerpf(l, 29.0, smoothstep(-214.0, -230.0, z))
	l = lerpf(l, 9.5, smoothstep(-280.0, -296.0, z))
	l = lerpf(l, 21.0, smoothstep(-344.0, -358.0, z))
	for p in PORTOES: # o vale aperta em cada portão
		l = minf(l, lerpf(7.5, l, smoothstep(3.0, 14.0, absf(z - p))))
	return l


static func caminho() -> Array[Vector2]:
	var l: Array[Vector2] = []
	for i in 23:
		var z: float = 50.0 - i * 20.0
		l.append(Vector2(eixo(z), z))
	return l


static func base(z: float) -> float:
	var h: float = 30.0 - 5.0 * smoothstep(20.0, -50.0, z) - 4.0 * smoothstep(-55.0, -130.0, z) - 4.0 * smoothstep(-132.0, -205.0, z)
	return h - 11.0 * smoothstep(-291.0, -316.0, z) - 3.0 * smoothstep(-336.0, -352.0, z)


static func altura(x: float, z: float) -> float:
	if _r1 == null:
		_r1 = FastNoiseLite.new()
		_r1.seed = 61
		_r1.frequency = 0.03
		_r2 = FastNoiseLite.new()
		_r2.seed = 9
		_r2.frequency = 0.09
	var a: float = _r1.get_noise_2d(x, z)
	var b: float = _r2.get_noise_2d(x, z)
	var liso: float = 1.0 - smoothstep(-214.0, -226.0, z) * smoothstep(-300.0, -284.0, z) * 0.85 # rua da cidade
	liso *= smoothstep(12.0, 24.0, Vector2(x - ARENA.x, z - ARENA.y).length()) * 0.8 + 0.2
	var h: float = base(z) + (a * 2.6 + b * 0.9) * liso
	var d: float = absf(x - eixo(z)) - largura(z)
	d = maxf(d, maxf(z - 52.0, -396.0 - z))
	if d > 0.0:
		h += smoothstep(0.0, 13.0, d) * (21.0 + a * 12.0) + minf(d, 10.0) * (0.25 + 0.5 * absf(b))
	return h


## Paredão dos lados, portão fechado na frente e um teto de água.
static func prende(j: Jogo, p: Vector3) -> Vector3:
	var l: float = largura(p.z) + 1.6
	var e: float = eixo(p.z)
	p.x = clampf(p.x, e - l, e + l)
	p.y = minf(p.y, base(p.z) + TOPO)
	return j.abismo.prende(p) if j.abismo != null else p


static func malha(nome: String) -> Mesh:
	if not _malhas.has(nome):
		var c: Node = (load("res://assets/feras/%s.glb" % nome) as PackedScene).instantiate()
		_malhas[nome] = (c.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh
		c.free()
	return _malhas[nome] as Mesh


static func pedra(tom: Vector3 = Vector3.ONE, escala: float = 0.3, brilha: float = 0.0) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://assets/shaders/fundo.gdshader") as Shader
	m.set_shader_parameter("foto", load("res://assets/texturas/pedra.jpg"))
	m.set_shader_parameter("areia", load("res://assets/texturas/areia.jpg"))
	m.set_shader_parameter("tom", tom)
	m.set_shader_parameter("escala", escala)
	m.set_shader_parameter("brilha", brilha)
	return m


static func poe(m: Node3D, nome: String, pos: Vector3, giro: Vector3, esc: float, mat: Material, longe: float = 90.0) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = malha(nome)
	n.material_override = mat
	n.position = pos
	n.rotation_degrees = giro
	n.scale = Vector3.ONE * esc
	n.visibility_range_end = longe
	m.add_child(n)
	return n


static func monta(m: Mundo) -> void:
	_relevo(m)
	_corais(m)
	_algas(m)
	_navios(m)
	_cidade(m)
	_fossa(m)
	_fachos(m)
	for r: Array in RESPIROS:
		respiro(m, Vector2(eixo(r[1]) + r[0], r[1]))
	for q: Vector3 in [Vector3(-3, 6, 12), Vector3(6, 7, -30), Vector3(-6, 8, -96), Vector3(10, 9, -160), Vector3(-12, 8, -240), Vector3(12, 7, -262)]:
		_cardume(m, Vector3(eixo(q.z) + q.x, base(q.z) + q.y, q.z))


static func _relevo(m: Mundo) -> void:
	var passo: float = 2.0
	var nx: int = 72
	var x0: float = -71.0
	var mat: ShaderMaterial = pedra(Vector3(0.44, 0.47, 0.46), 0.11)
	mat.set_shader_parameter("chao", 1.0)
	for bloco in 5: # em pedaços, para a placa só desenhar o que aparece
		var nz: int = 49
		var z0: float = -418.0 + bloco * 96.0
		var h := PackedFloat32Array()
		h.resize((nx + 2) * (nz + 2))
		for k in nz + 2:
			for i in nx + 2:
				h[k * (nx + 2) + i] = altura(x0 + (i - 1) * passo, z0 + (k - 1) * passo)
		var v := PackedVector3Array()
		var n := PackedVector3Array()
		var c := PackedColorArray()
		var ix := PackedInt32Array()
		for k in nz:
			for i in nx:
				var q: int = (k + 1) * (nx + 2) + i + 1
				var nn := Vector3(h[q - 1] - h[q + 1], passo * 2.0, h[q - nx - 2] - h[q + nx + 2]).normalized()
				v.append(Vector3(x0 + i * passo, h[q], z0 + k * passo))
				n.append(nn)
				c.append(Color(smoothstep(0.74, 0.92, nn.y), 0, 0))
				if k < nz - 1 and i < nx - 1:
					var o: int = k * nx + i
					ix.append_array(PackedInt32Array([o, o + 1, o + nx, o + 1, o + nx + 1, o + nx]))
		var a: Array = []
		a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = v
		a[Mesh.ARRAY_NORMAL] = n
		a[Mesh.ARRAY_COLOR] = c
		a[Mesh.ARRAY_INDEX] = ix
		var am := ArrayMesh.new()
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
		var mi := MeshInstance3D.new()
		mi.mesh = am
		mi.material_override = mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.add_child(mi)
		var fs := PackedVector3Array()
		fs.resize(ix.size())
		for k in ix.size():
			fs[k] = v[ix[k]]
		var forma := ConcavePolygonShape3D.new()
		forma.set_faces(fs)
		m._colisor(forma, Transform3D.IDENTITY)


## Lugar solto dentro do vale, longe do meio do caminho e do que já foi posto.
static func _solto(m: Mundo, rng: RandomNumberGenerator, z0: float, z1: float, folga: float, meio: float = 3.5) -> Vector3:
	for k in 30:
		var z: float = rng.randf_range(z1, z0)
		var l: float = largura(z) + 1.0
		var dx: float = rng.randf_range(-l, l)
		if absf(dx) < meio:
			continue
		var p := Vector2(eixo(z) + dx, z)
		var bom: bool = p.distance_to(ARENA) > 17.0
		for o in m.obstaculos:
			bom = bom and p.distance_to(Vector2(o.x, o.y)) > o.z + folga
		for r: Array in RESPIROS:
			bom = bom and p.distance_to(Vector2(eixo(r[1]) + r[0], r[1])) > folga + 1.5
		if bom:
			return Vector3(p.x, altura(p.x, z), z)
	return Vector3.INF


static func _monte(m: Mundo, nome: String, mat: Material, quantos: int, z0: float, z1: float, tam: Vector2, semente: int, duro: float = 0.0) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = semente
	var fatia: float = 26.0
	var z: float = z0
	while z > z1: # cópias juntas por trecho: o que ficou para trás some
		var fim: float = maxf(z - fatia, z1)
		var xfs: Array[Transform3D] = []
		for i in maxi(1, roundi(quantos * (z - fim) / (z0 - z1))):
			var p: Vector3 = _solto(m, rng, z, fim, 0.7)
			if p == Vector3.INF:
				continue
			var s: float = rng.randf_range(tam.x, tam.y)
			var b := Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3.RIGHT, rng.randf_range(-0.16, 0.16))
			xfs.append(Transform3D(b.scaled(Vector3.ONE * s), p - Vector3(0, 0.08 * s, 0)))
			if duro > 0.0:
				m._cilindro(p.x, p.z, duro * s, 3.0 * s)
		m._copias(malha(nome), mat, xfs, [] as Array[Color], 62.0, false)
		z = fim


static func _corais(m: Mundo) -> void:
	_monte(m, "coral_a", pedra(Vector3(0.72, 0.7, 0.66), 0.5), 44, 46.0, -50.0, Vector2(0.9, 2.2), 1, 0.3)
	_monte(m, "coral_b", pedra(Vector3(0.95, 0.6, 0.5), 0.5, 0.12), 34, 46.0, -50.0, Vector2(0.8, 1.9), 2, 0.75)
	_monte(m, "coral_a", pedra(Vector3(0.5, 0.6, 0.6), 0.5), 20, -130.0, -286.0, Vector2(0.6, 1.4), 3)
	_monte(m, "coral_b", pedra(Vector3(0.4, 0.75, 0.8), 0.5, 0.35), 34, -286.0, -396.0, Vector2(0.6, 1.5), 4)
	var rng := RandomNumberGenerator.new() # pedras grandes
	rng.seed = 12
	var mat: ShaderMaterial = pedra(Vector3(0.24, 0.27, 0.28), 0.16)
	for i in 46:
		var p: Vector3 = _solto(m, rng, 40.0, -340.0, 2.2, 6.0)
		if p == Vector3.INF:
			continue
		var s: float = rng.randf_range(1.2, 3.2)
		var f := Forma.new()
		f.pedra(i % 3, Vector3(1, 0.8, 1), Vector3.ZERO, Color.WHITE)
		var n: MeshInstance3D = f.no(m)
		n.material_override = mat
		n.position = p + Vector3(0, 0.2 * s, 0)
		n.rotation.y = rng.randf() * TAU
		n.scale = Vector3.ONE * s
		n.visibility_range_end = 75.0
		m._cilindro(p.x, p.z, s * 0.85, s * 1.2)


## Uma alga de um metro; a cópia estica até o tamanho certo.
static func _pe_de_alga(folhas: int, larga: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var quad: Callable = func(a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3, tom: float) -> void:
		for q: Array in [[a, 0.0], [b, 1.0], [c, 1.0], [a, 0.0], [c, 1.0], [d, 0.0]]:
			st.set_normal(n)
			st.set_uv(Vector2(q[1], 0))
			st.set_color(Color(tom, tom, tom))
			st.add_vertex(q[0])
	for k in 6: # talo
		var y0: float = k / 6.0
		var y1: float = (k + 1) / 6.0
		quad.call(Vector3(-0.006, y0, 0), Vector3(0.006, y0, 0), Vector3(0.006, y1, 0), Vector3(-0.006, y1, 0), Vector3(0, 0.4, 1).normalized(), 0.8)
	for i in folhas:
		var y: float = 0.06 + 0.93 * i / float(folhas)
		var a: float = i * 2.4
		var d := Vector3(cos(a), 0, sin(a))
		var l: Vector3 = d.cross(Vector3.UP) * larga
		var c: float = (0.085 + 0.03 * sin(i * 1.7)) * (1.15 - 0.5 * y)
		var p0 := Vector3(0, y, 0)
		var p1: Vector3 = p0 + d * c * 0.5 + Vector3(0, 0.05, 0)
		var p2: Vector3 = p0 + d * c + Vector3(0, 0.085, 0)
		var n: Vector3 = (d * 0.3 + Vector3.UP).normalized()
		var tom: float = 0.75 + 0.45 * fmod(i * 0.37, 1.0)
		quad.call(p0 - l * 0.25, p0 + l * 0.25, p1 + l, p1 - l, n, tom)
		quad.call(p1 - l, p1 + l, p2 + l * 0.15, p2 - l * 0.15, n, tom)
	return st.commit()


static func _algas(m: Mundo) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 21
	var alta := ShaderMaterial.new()
	alta.shader = load("res://assets/shaders/alga.gdshader") as Shader
	var baixa: ShaderMaterial = alta.duplicate()
	baixa.set_shader_parameter("raiz", Color(0.06, 0.09, 0.05))
	baixa.set_shader_parameter("ponta", Color(0.14, 0.2, 0.1))
	baixa.set_shader_parameter("forca", 1.6)
	var ma: ArrayMesh = _pe_de_alga(38, 0.0105)
	var mb: ArrayMesh = _pe_de_alga(14, 0.026)
	for t: Array in [[-54.0, -128.0, 330, 6.5, 13.0, true], [-128.0, -205.0, 40, 5.0, 9.0, true], [40.0, -50.0, 26, 4.0, 7.0, true], [44.0, -130.0, 420, 0.7, 1.7, false], [-130.0, -290.0, 380, 0.6, 1.5, false]]:
		var z: float = t[0]
		while z > float(t[1]):
			var fim: float = maxf(z - 19.0, t[1])
			var xfs: Array[Transform3D] = []
			var n: int = roundi(float(t[2]) * (z - fim) / (float(t[0]) - float(t[1])))
			var c := Vector3.ZERO
			for i in n:
				if i % 5 == 0: # nascem em moitas
					c = _solto(m, rng, z, fim, 0.4, 4.5 if t[5] else 1.0)
				if c == Vector3.INF:
					continue
				var x: float = c.x + rng.randf_range(-1.5, 1.5)
				var zz: float = c.z + rng.randf_range(-1.5, 1.5)
				var s: float = rng.randf_range(t[3], t[4])
				xfs.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s * 0.75, s, s * 0.75)), Vector3(x, altura(x, zz) - 0.05, zz)))
			m._copias(ma if t[5] else mb, alta if t[5] else baixa, xfs, [] as Array[Color], 58.0 if t[5] else 32.0, false)
			z = fim


static func _navios(m: Mundo) -> void:
	var mad: ShaderMaterial = pedra(Vector3(1.25, 1.1, 0.95), 0.7)
	# [afastado, z, giro, tombo, afunda, tamanho]
	for q: Array in [[-13.0, -160.0, 24.0, 17.0, 0.7, 1.0], [14.0, -186.0, -38.0, -24.0, 1.1, 1.15], [-20.0, -198.0, 80.0, 34.0, 1.6, 0.8], [16.0, -146.0, 150.0, 40.0, 1.9, 0.75]]:
		var x: float = eixo(q[1]) + float(q[0])
		var p := Vector3(x, altura(x, q[1]) - float(q[4]), q[1])
		poe(m, "navio", p, Vector3(4, q[2], q[3]), q[5], mad, 105.0)
		var d := Vector2(-sin(deg_to_rad(q[2])), -cos(deg_to_rad(q[2])))
		for k in 6: # o casco é duro
			var o: Vector2 = Vector2(x, q[1]) + d * (k - 2.5) * 3.9 * float(q[5])
			m._cilindro(o.x, o.y, (2.6 if k > 0 and k < 5 else 1.7) * float(q[5]), 6.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 31
	var f := Forma.new() # canhões e âncoras largados
	for i in 9:
		var p: Vector3 = _solto(m, rng, -138.0, -206.0, 1.4)
		if p == Vector3.INF:
			continue
		var a: float = rng.randf() * TAU
		var d := Vector3(cos(a), 0.12, sin(a))
		if i % 3 == 0:
			f.osso(p + Vector3(0, 0.3, 0), p + Vector3(0, 0.3, 0) + d * 2.6, 0.12, 0.12, Color(0.14, 0.11, 0.1), Forma.METAL)
			f.osso(p + d.cross(Vector3.UP) * 1.0 + Vector3(0, 0.6, 0), p + Vector3(0, 0.25, 0), 0.05, 0.13, Color(0.14, 0.11, 0.1), Forma.METAL)
			f.osso(p - d.cross(Vector3.UP) * 1.0 + Vector3(0, 0.6, 0), p + Vector3(0, 0.25, 0), 0.05, 0.13, Color(0.14, 0.11, 0.1), Forma.METAL)
			f.anel(0.2, 0.3, p + d * 2.8 + Vector3(0, 0.3, 0), Color(0.14, 0.11, 0.1), Vector3(70, 0, 0), Forma.METAL)
		else:
			f.osso(p + Vector3(0, 0.3, 0), p + Vector3(0, 0.3, 0) + d * 2.2, 0.27, 0.19, Color(0.13, 0.13, 0.12), Forma.METAL)
			f.anel(0.16, 0.26, p + Vector3(0, 0.3, 0) + d * 2.2, Color(0.13, 0.13, 0.12), Vector3(90, -rad_to_deg(a) + 90, 0), Forma.METAL)
	f.no(m)


static func _bloco(m: Mundo, tam: Vector3, pos: Vector3, giro: Vector3, mat: Material, duro: bool = true) -> void:
	var f := Forma.new()
	f.caixa(tam, Vector3.ZERO, Color.WHITE, Vector3.ZERO, 0.12)
	var n: MeshInstance3D = f.no(m)
	n.material_override = mat
	n.position = pos
	n.rotation_degrees = giro
	n.visibility_range_end = 95.0
	if duro:
		var s := BoxShape3D.new()
		s.size = tam
		m._colisor(s, n.transform)
		m.obstaculos.append(Vector3(pos.x, pos.z, maxf(tam.x, tam.z) * 0.5))


static func _cidade(m: Mundo) -> void:
	var mar: ShaderMaterial = pedra(Vector3(0.8, 0.86, 0.82), 0.28)
	var esc: ShaderMaterial = pedra(Vector3(0.36, 0.43, 0.4), 0.22)
	var bl: ShaderMaterial = pedra(Vector3(0.3, 0.34, 0.33), 0.2)
	for i in 9: # avenida de colunas
		for s: float in [-1.0, 1.0]:
			var z: float = -222.0 - i * 7.2
			var x: float = s * (7.5 if i % 2 == 0 else 8.1)
			if (i == 3 and s > 0.0) or (i == 6 and s < 0.0): # duas caídas atravessadas
				poe(m, "coluna", Vector3(x, altura(x, z) + 0.55, z), Vector3(0, 0, 84 * s), 1.0, mar)
				for k in 4:
					m._cilindro(x - s * (0.8 + k * 1.4), z, 0.75, 1.3)
				continue
			poe(m, "coluna", Vector3(x, altura(x, z) - 0.1, z), Vector3(3 * sin(i * 2.0), i * 50, 3 * cos(i)), 1.12 + 0.2 * sin(i * 3.0), mar)
			m._cilindro(x, z, 0.85, 8.0)
	for q: Array in [[-17.0, -232.0, 40.0], [18.0, -238.0, -30.0], [-19.0, -256.0, 10.0], [17.0, -262.0, -15.0], [-14.0, -278.0, -35.0], [15.0, -280.0, 30.0], [24.0, -250.0, 5.0], [-25.0, -243.0, -8.0]]: # casas sem teto
		var g: float = deg_to_rad(q[2])
		var c := Vector3(q[0], 0, q[1])
		for k in 4:
			var a: float = g + k * PI * 0.5
			var d := Vector3(sin(a), 0, cos(a))
			var alto: float = 3.2 + 1.9 * sin(k * 2.3 + q[1])
			var o: Vector3 = c + d * 3.0
			if k == (0 if q[0] > 0.0 else 2): # a porta
				for s: float in [-1.0, 1.0]:
					var oo: Vector3 = o + d.cross(Vector3.UP) * 2.2 * s
					_bloco(m, Vector3(1.7, alto, 0.6), Vector3(oo.x, altura(oo.x, oo.z) + alto * 0.5 - 0.3, oo.z), Vector3(0, rad_to_deg(a), 2.0 * s), bl)
				continue
			var l: float = 6.2
			var f := Forma.new()
			f.caixa(Vector3(l, alto, 0.6), Vector3.ZERO, Color.WHITE, Vector3.ZERO, 0.1)
			f.caixa(Vector3(l * 0.45, 1.6, 0.6), Vector3(-l * 0.2, alto * 0.5 + 0.5, 0), Color.WHITE, Vector3(0, 0, 5), 0.1)
			var n: MeshInstance3D = f.no(m)
			n.material_override = bl
			n.position = Vector3(o.x, altura(o.x, o.z) + alto * 0.5 - 0.4, o.z)
			n.rotation = Vector3(0.02 * k, a, 0)
			n.visibility_range_end = 95.0
			var sh := BoxShape3D.new()
			sh.size = Vector3(l, alto, 0.6)
			m._colisor(sh, n.transform)
			for t: float in [-2.1, 0.0, 2.1]:
				var oo: Vector3 = o + d.cross(Vector3.UP) * t
				m.obstaculos.append(Vector3(oo.x, oo.z, 0.9))
	poe(m, "estatua", Vector3(-10.5, altura(-10.5, -286.0) - 1.4, -286.0), Vector3(-10, 148, 12), 1.15, mar, 110.0)
	m._cilindro(-10.5, -286.0, 2.5, 7.0)
	poe(m, "estatua", Vector3(13.0, altura(13.0, -218.0) - 2.2, -218.0), Vector3(14, 200, -24), 0.95, mar, 110.0)
	m._cilindro(13.0, -218.0, 2.2, 6.0)
	for i in 5: # três degraus largos e um pórtico
		_bloco(m, Vector3(1.6, 9.0, 1.6), Vector3([-6.6, 6.6, -6.6, 6.6, 0.0][i], altura(0, -216.0) + 4.2, [-215.5, -215.5, -283.0, -283.0, -900.0][i]), Vector3(0, 0, 1.5 * sin(i * 4.0)), esc, i < 4)
	for z: float in [-215.5, -283.0]:
		_bloco(m, Vector3(16.0, 1.5, 2.0), Vector3(0, altura(0, z) + 9.2, z), Vector3(0, 0, 1.8), esc, false)


static func _fossa(m: Mundo) -> void:
	var osso: ShaderMaterial = pedra(Vector3(1.0, 1.0, 0.95), 0.5)
	poe(m, "ossada", Vector3(eixo(-318.0) + 1.0, altura(eixo(-318.0) + 1.0, -318.0) + 0.3, -318.0), Vector3(-3, 186, 3), 1.25, osso, 95.0)
	poe(m, "ossada", Vector3(11.0, altura(11.0, -360.0) - 0.6, -358.0), Vector3(0, 60, 24), 0.8, osso, 90.0)
	var esp: ShaderMaterial = pedra(Vector3(0.26, 0.29, 0.31), 0.2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 44
	for i in 34: # agulhas de pedra nas bordas
		var z: float = rng.randf_range(-396.0, -292.0)
		var s: float = -1.0 if i % 2 == 0 else 1.0
		var x: float = eixo(z) + s * (largura(z) + rng.randf_range(0.6, 5.0))
		var alto: float = rng.randf_range(4.0, 12.0)
		var f := Forma.new()
		f.osso(Vector3.ZERO, Vector3(-s * alto * 0.2, alto, rng.randf_range(-1, 1)), alto * 0.17, 0.12, Color.WHITE)
		f.osso(Vector3(s * 0.8, 0, 1.0), Vector3(s * 0.4, alto * 0.55, 1.6), alto * 0.12, 0.08, Color.WHITE)
		var n: MeshInstance3D = f.no(m)
		n.material_override = esp
		n.position = Vector3(x, altura(x, z) - 0.6, z)
		n.visibility_range_end = 85.0


static func _fachos(m: Mundo) -> void:
	for i in 13:
		var z: float = 42.0 - i * 13.5
		var x: float = eixo(z) + 11.0 * sin(i * 2.4)
		for k in 2:
			var q := QuadMesh.new()
			q.size = Vector2(3.2 + 1.5 * (i % 3), 26.0)
			var mi := MeshInstance3D.new()
			mi.mesh = q
			var mat := ShaderMaterial.new()
			mat.shader = load("res://assets/shaders/facho.gdshader") as Shader
			mat.set_shader_parameter("semente", float(i))
			mi.material_override = mat
			mi.position = Vector3(x, base(z) + 11.0, z)
			mi.rotation_degrees = Vector3(0, 90.0 * k + 30.0 * i, 14.0)
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mi.visibility_range_end = 70.0
			m.add_child(mi)


static func bolhas(quantas: int, vida: float, sobe: float, tam: float) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	var s := SphereMesh.new()
	s.radius = tam
	s.height = tam * 2.0
	s.radial_segments = 8
	s.rings = 4
	if not _malhas.has("bolha"):
		var mt := StandardMaterial3D.new()
		mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mt.albedo_color = Color(0.5, 0.85, 0.9, 0.2)
		mt.emission_enabled = true
		mt.emission = Color(0.12, 0.3, 0.32)
		mt.rim_enabled = true
		mt.rim = 1.0
		mt.roughness = 0.08
		_malhas["bolha"] = mt
	s.material = _malhas["bolha"] as StandardMaterial3D
	p.mesh = s
	p.amount = quantas
	p.lifetime = vida
	p.direction = Vector3.UP
	p.spread = 9.0
	p.gravity = Vector3.ZERO
	p.initial_velocity_min = sobe * 0.7
	p.initial_velocity_max = sobe
	p.scale_amount_min = 0.4
	p.scale_amount_max = 1.5
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 0.18
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return p


static func respiro(m: Mundo, c: Vector2) -> void:
	var p := Vector3(c.x, altura(c.x, c.y), c.y)
	poe(m, "respiro", p - Vector3(0, 0.15, 0), Vector3(0, c.y * 7.0, 0), 0.9, pedra(Vector3(0.7, 0.7, 0.68), 0.4), 80.0)
	m._cilindro(c.x, c.y, 0.55, 1.2)
	var b: CPUParticles3D = bolhas(22, 3.4, 2.6, 0.1)
	b.position = p + Vector3(0, 1.1, 0)
	b.visibility_range_end = 60.0
	m.add_child(b)
	m._fogos.append(p + Vector3(0, 1.9, 0))
	Multi.halo(m, p + Vector3(0, 1.5, 0), 2.6, Color(0.35, 0.9, 0.85), 0.3)


static func _cardume(m: Mundo, p: Vector3) -> void:
	if not _malhas.has("peixe"):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for s: float in [-1.0, 1.0]:
			for t: Array in [[Vector3(0, 0, 0.26), Vector3(s * 0.05, 0.02, 0.02), Vector3(0, 0.1, 0.02)], [Vector3(0, 0, 0.26), Vector3(0, -0.09, 0.02), Vector3(s * 0.05, 0.02, 0.02)], [Vector3(0, 0, -0.24), Vector3(0, 0.1, 0.02), Vector3(s * 0.05, 0.02, 0.02)], [Vector3(0, 0, -0.24), Vector3(s * 0.05, 0.02, 0.02), Vector3(0, -0.09, 0.02)], [Vector3(0, 0, -0.2), Vector3(0, 0.1, -0.36), Vector3(0, -0.1, -0.36)]]:
				for v: Vector3 in t:
					st.set_normal(Vector3(s, 0.3, 0).normalized())
					st.add_vertex(v)
		_malhas["peixe"] = st.commit()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = _malhas["peixe"] as Mesh
	mm.instance_count = 46
	for i in 46:
		mm.set_instance_transform(i, Transform3D.IDENTITY)
		mm.set_instance_custom_data(i, Color(randf(), randf(), randf(), randf()))
	var n := MultiMeshInstance3D.new()
	n.multimesh = mm
	var mat := ShaderMaterial.new()
	mat.shader = load("res://assets/shaders/cardume.gdshader") as Shader
	n.material_override = mat
	n.position = p
	n.custom_aabb = AABB(Vector3(-8, -4, -8), Vector3(16, 8, 16))
	n.visibility_range_end = 60.0
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.add_child(n)
