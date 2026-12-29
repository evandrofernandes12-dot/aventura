class_name Torre
extends RefCounted
## Torre da Rainha Sem Hora: pedaços de todas as épocas flutuando em volta do lugar onde o tempo parou.

const CAMINHO: Array[Vector2] = [Vector2(0, 56), Vector2(0, 44), Vector2(0, 30), Vector2(0, 23), Vector2(0, 10), Vector2(0, -3), Vector2(0, -38), Vector2(0, -56)]
const PRACA := Vector2(0, 44)
const ARENA := Vector2(0, -56)
const CASAS: Array = []
## x, z, raio, altura do topo: pátio, praça do meio, Norte, Vale, Deserto, Amanhã, arena
const ILHAS: Array[Vector4] = [Vector4(0, 44, 14, 1), Vector4(0, 10, 13, 1), Vector4(-27, 14, 10, 4), Vector4(-18, -13, 10, 2), Vector4(18, -13, 10, 2), Vector4(27, 14, 10, 4), Vector4(0, -56, 18, 10)]
const VAZIO: float = -40.0
const PE := Vector3(0, 1.0, -2.4) # começo da escadaria
const TOPO := Vector3(0, 10.04, -37.8)
const PEDRA := Color(0.36, 0.3, 0.55)
const OURO := Color(0.95, 0.72, 0.3)
const LUZ: Array[Color] = [Color(0.4, 0.88, 1.0), Color(0.55, 1.0, 0.35), Color(1.0, 0.75, 0.25), Color(1.0, 0.35, 0.7)] # uma cor por época

static var escada: bool = false


static func _topo(x: float, z: float, folga: float) -> float:
	var h: float = VAZIO
	for i in ILHAS:
		if Vector2(x - i.x, z - i.y).length_squared() < (i.z + folga) * (i.z + folga):
			h = maxf(h, i.w)
	return h


static func altura(x: float, z: float) -> float:
	var h: float = _topo(x, z, 0.25)
	if h > VAZIO:
		return h
	if absf(x) < 1.9 and z > 22.5 and z < 30.8:
		return 1.0
	if escada and absf(x) < 2.4 and z < PE.z and z > TOPO.z:
		return lerpf(PE.y, TOPO.y, (z - PE.z) / (TOPO.z - PE.z))
	return VAZIO


## Centro da ilha de cada selo (0 = Norte, 1 = Vale, 2 = Deserto, 3 = Amanhã).
static func selo(i: int) -> Vector3:
	var q: Vector4 = ILHAS[i + 2]
	return Vector3(q.x, q.w, q.y)


static func monta(m: Mundo) -> void:
	escada = false
	_ilhas(m)
	_patio(m)
	_epocas(m)
	_arena(m)
	m.abre_portal(Mundo.no_chao(0, 55.8), "volta_futuro", "ILHAS DO AMANHÃ")


static func _ilhas(m: Mundo) -> void:
	var f: Forma = m._forma()
	var tons: Array[Color] = [PEDRA, PEDRA, Color(0.55, 0.66, 0.85), Color(0.5, 0.38, 0.3), Color(0.8, 0.58, 0.36), Color(0.88, 0.88, 1.0), PEDRA.darkened(0.15)]
	for i in ILHAS.size():
		var q: Vector4 = ILHAS[i]
		var c := Vector3(q.x, q.w, q.y)
		var r: float = q.z
		_piso(m, q, i)
		f.cil(r + 0.25, r + 0.25, 0.5, c - Vector3(0, 0.29, 0), tons[i], Vector3.ZERO, Forma.FOSCO, 48)
		f.anel(r + 0.08, r + 0.36, c - Vector3(0, 0.3, 0), OURO if i in [0, 1, 6] else LUZ[i - 2], Vector3.ZERO, Forma.METAL if i in [0, 1, 6] else Forma.BRILHO)
		if i < 6: # pedra arrancada do chão, com a raiz pontuda
			f.cil(r * 0.68, r + 0.05, r * 0.36, c - Vector3(0, 0.5 + r * 0.18, 0), tons[i].darkened(0.25), Vector3(0, r * 20, 0), Forma.FOSCO, 11)
			f.cil(r * 0.3, r * 0.66, r * 0.4, c - Vector3(0, 0.5 + r * 0.55, 0), tons[i].darkened(0.38), Vector3(4, r * 41, 3), Forma.FOSCO, 9)
			f.cil(0.0, r * 0.28, r * 0.5, c - Vector3(0, 0.5 + r * 0.98, 0), tons[i].darkened(0.48), Vector3(-4, r * 63, 0), Forma.FOSCO, 7)
			for k in 7:
				var a: float = TAU * k / 7.0 + i
				f.osso(c + Vector3(cos(a) * r * 0.97, -0.9, sin(a) * r * 0.97), c + Vector3(cos(a + 0.2) * r * 0.72, -r * 0.36, sin(a + 0.2) * r * 0.72), 0.09, 0.02, Boneco.VIOLETA, Forma.BRILHO)
		var s := CylinderShape3D.new()
		s.radius = r + 0.25
		s.height = 2.0
		m._colisor(s, Transform3D(Basis.IDENTITY, c - Vector3(0, 1.0, 0)))
	# ponte do pátio até a praça: lajes soltas que ficaram no ar
	for k in 9:
		f.caixa(Vector3(3.7, 0.36, 0.86), Vector3(0, 0.84, 23.0 + k * 0.92), PEDRA.lightened(0.05 * (k % 3)), Vector3(0, 3.0 * sin(k * 2.0), 0), 0.08)
		for sx: float in [-1.0, 1.0]:
			f.caixa(Vector3(0.12, 0.08, 0.5), Vector3(sx * 1.6, 1.03, 23.0 + k * 0.92), OURO, Vector3.ZERO, 0.0, Forma.BRILHO)
	var piso := BoxShape3D.new()
	piso.size = Vector3(3.8, 1.0, 9.0)
	m._colisor(piso, Transform3D(Basis.IDENTITY, Vector3(0, 0.5, 26.6)))
	for sx: float in [-1.0, 1.0]:
		var lado := BoxShape3D.new()
		lado.size = Vector3(0.2, 3.0, 6.4)
		m._colisor(lado, Transform3D(Basis.IDENTITY, Vector3(sx * 1.95, 1.4, 26.7)))
	f.no(m)
	var p := PlaneMesh.new() # tempestade lá embaixo
	p.size = Vector2(800, 800)
	var mat := ShaderMaterial.new()
	mat.shader = load("res://assets/shaders/nuvens.gdshader") as Shader
	mat.set_shader_parameter("clara", Color(0.72, 0.3, 0.72) if not Mundo.salvo else Color(1.0, 0.8, 0.8))
	mat.set_shader_parameter("escura", Color(0.12, 0.07, 0.3) if not Mundo.salvo else Color(0.5, 0.5, 0.85))
	mat.set_shader_parameter("longe", Color(0.92, 0.36, 0.5) if not Mundo.salvo else Color(1.0, 0.8, 0.62))
	var n := MeshInstance3D.new()
	n.mesh = p
	n.material_override = mat
	n.position = Vector3(0, -30, -50)
	m.mar = mat
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.add_child(n)


## Chão de cada ilha com a textura da sua época; o miolo é calçado.
static func _piso(m: Mundo, q: Vector4, i: int) -> void:
	var dados: Array = [
		["grama", Vector3(0.6, 0.75, 0.95), Vector3(0.9, 0.95, 1.2), Vector3(0.95, 0.8, 1.45)],
		["grama", Vector3(0.6, 0.75, 0.95), Vector3(0.9, 0.95, 1.2), Vector3(0.95, 0.8, 1.45)],
		["neve", Vector3(0.78, 0.9, 1.12), Vector3(1.0, 1.02, 1.08), Vector3(0.95, 1.1, 1.5)],
		["grama", Vector3(0.7, 1.35, 0.5), Vector3(1.12, 1.5, 0.6), Vector3(1.05, 0.95, 0.75)],
		["areia", Vector3(0.86, 0.66, 0.42), Vector3(1.0, 0.8, 0.5), Vector3(1.6, 1.15, 0.75)],
		["grama", Vector3(0.25, 1.25, 1.5), Vector3(0.75, 1.55, 1.9), Vector3(1.75, 1.65, 2.1)],
		["grama", Vector3.ONE, Vector3.ONE, Vector3(0.72, 0.58, 1.15)]][i]
	var mat := ShaderMaterial.new()
	mat.shader = load("res://assets/shaders/chao.gdshader") as Shader
	for t: Array in [["grama", dados[0]], ["terra", "terra"], ["areia", "areia"], ["rocha", "pedra"], ["calcada", "paralelepipedo"]]:
		mat.set_shader_parameter(t[0], load("res://assets/texturas/%s.jpg" % t[1]))
	mat.set_shader_parameter("tom1", dados[1])
	mat.set_shader_parameter("tom2", dados[2])
	mat.set_shader_parameter("tom_calcada", dados[3])
	var miolo: float = [9.0, 13.0, 3.6, 3.6, 3.6, 3.6, 20.0][i]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_normal(Vector3.UP)
	var aneis: int = int(q.z / 0.9)
	for k in aneis + 1:
		for g in 49:
			var a: float = TAU * g / 48.0
			var r: float = (q.z - 0.1) * k / aneis
			var p := Vector2(q.x + cos(a) * r, q.y + sin(a) * r)
			var calc: float = 1.0 - smoothstep(miolo, miolo + 1.3, r)
			if i < 2:
				calc = maxf(calc, 1.0 - smoothstep(1.9, 2.9, Mundo.perto_caminho(p)))
			st.set_color(Color(0, 0, 0, calc))
			st.add_vertex(Vector3(p.x, q.w + 0.012, p.y))
	for k in aneis:
		for g in 48:
			var o: int = k * 49 + g
			for v: int in [o, o + 49, o + 50, o, o + 50, o + 1]:
				st.add_index(v)
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.add_child(mi)


## Mostrador de relógio desenhado no chão.
static func _mostrador(f: Forma, c: Vector3, r: float, cor: Color, grupo: int = Forma.METAL) -> void:
	f.anel(r, r + 0.22, c, cor, Vector3.ZERO, grupo)
	f.anel(r * 0.3, r * 0.3 + 0.14, c, cor, Vector3.ZERO, grupo)
	for i in 12:
		var a: float = TAU * i / 12.0
		f.caixa(Vector3(0.36 if i % 3 == 0 else 0.2, 0.07, r * (0.2 if i % 3 == 0 else 0.11)), c + Vector3(sin(a), 0, cos(a)) * r * 0.84 + Vector3(0, 0.03, 0), cor, Vector3(0, rad_to_deg(a), 0), 0.0, grupo)


static func _arvores(m: Mundo, pontos: Array, cor: Color) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = pontos.size() * 7
	var troncos: Array[Transform3D] = []
	var copas: Array[Transform3D] = []
	var cores: Array[Color] = []
	for p: Vector2 in pontos:
		var h: float = rng.randf_range(2.4, 3.2)
		var y: float = Mundo.altura(p.x, p.y)
		troncos.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(h * 0.13, h * 0.9, h * 0.13)), Vector3(p.x, y + h * 0.6, p.y)))
		for k in 4:
			var o := Vector3(rng.randf_range(-1, 1), rng.randf_range(-0.2, 0.7), rng.randf_range(-1, 1)) * h * 0.3
			copas.append(Mundo._solta(Vector3(p.x, y + h * 1.25, p.y) + o, h * rng.randf_range(0.38, 0.5), rng))
			cores.append(cor.darkened(rng.randf() * 0.2))
		m._cilindro(p.x, p.y, h * 0.14)
	m._copias(Mundo._tronco(), Mundo._casca(), troncos, [], 0.0, true)
	m._copias(Mundo._copa(), Mundo._folha("galho", 0.03, 2.1), copas, cores, 0.0, true)


static func _capim(m: Mundo, q: Vector4, dentro: float, c1: Color, c2: Color, semente: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = semente
	var tufos: Array[Transform3D] = []
	var cores: Array[Color] = []
	for i in int(q.z * q.z * 1.2):
		var r: float = sqrt(rng.randf()) * (q.z - 0.8)
		var p := Vector2(q.x, q.y) + Vector2.from_angle(rng.randf() * TAU) * r
		if r < dentro or Mundo.perto_caminho(p) < 3.0:
			continue
		tufos.append(Mundo._solta(Vector3(p.x, q.w - 0.05, p.y), rng.randf_range(0.45, 0.95), rng))
		cores.append(c1.lerp(c2, rng.randf()))
	m._copias(Mundo._tufo(), Mundo._folha("capim", 0.16, 1.9), tufos, cores, 60.0, false)


static func _patio(m: Mundo) -> void:
	var f: Forma = m._forma()
	_mostrador(f, Vector3(0, 1.0, 44), 6.4, OURO)
	_mostrador(f, Vector3(0, 1.0, 10), 9.6, OURO)
	# arco de entrada da praça, partido e com o pedaço de cima flutuando
	for sx: float in [-1.0, 1.0]:
		for z: float in [31.6, 21.6]:
			var c := Vector3(sx * 3.1, 1.0, z)
			f.caixa(Vector3(1.1, 0.5, 1.1), c + Vector3(0, 0.25, 0), PEDRA.darkened(0.1), Vector3.ZERO, 0.1)
			f.cil(0.42, 0.34, 4.4, c + Vector3(0, 2.6, 0), PEDRA.lightened(0.12), Vector3.ZERO, Forma.FOSCO, 10)
			f.anel(0.3, 0.5, c + Vector3(0, 4.5, 0), OURO, Vector3.ZERO, Forma.METAL)
			f.cil(0.0, 0.26, 0.4, c + Vector3(0, 5.15, 0), Boneco.VIOLETA, Vector3.ZERO, Forma.BRILHO, 6)
			f.cil(0.26, 0.0, 0.7, c + Vector3(0, 5.7, 0), Boneco.VIOLETA.lightened(0.3), Vector3.ZERO, Forma.BRILHO, 6)
			m._cilindro(c.x, c.z, 0.6)
	# pedaços da vila que a Rainha levou
	f.no(m)
	for p: Vector2 in [Vector2(-7.4, 50), Vector2(7.4, 50), Vector2(-8.4, 38), Vector2(8.4, 38)]:
		m._poste(p.x, p.y)
	_arvores(m, [Vector2(-10.6, 46), Vector2(10.6, 43), Vector2(-10.4, 40.5), Vector2(10.0, 48.6)], Color(0.86, 0.42, 1.0))
	_arvores(m, [Vector2(-10.9, 9), Vector2(10.9, 9.6)], Color(0.5, 0.5, 1.0))
	_capim(m, ILHAS[0], 9.8, Color(0.35, 0.3, 0.75), Color(0.75, 0.4, 0.9), 5)


static func _epocas(m: Mundo) -> void:
	var f: Forma = m._forma()
	for i in 4:
		var c: Vector3 = selo(i)
		f.anel(3.3, 3.5, c, LUZ[i], Vector3.ZERO, Forma.BRILHO)
		var fora: Vector3 = (c - Vector3(0, c.y, 10)).normalized() # enfeites altos ficam para trás, sem tampar a vista
		var lado: Vector3 = fora.cross(Vector3.UP)
		for k in 7:
			var a: float = -1.5 + k * 0.5
			var p: Vector3 = c + (fora * cos(a) + lado * sin(a)) * (7.6 + 0.8 * (k % 2))
			var alto: float = 2.6 + 1.1 * ((k * 2) % 3)
			match i:
				0: # pinheiros com neve e cristais
					if k % 2 == 0:
						f.cil(0.2, 0.15, 1.0, p + Vector3(0, 0.5, 0), Mundo.MADEIRA)
						for n in 3:
							f.cil(1.25 - n * 0.32, 0.1, 1.5, p + Vector3(0, 1.4 + n * 0.9, 0), Color(0.12, 0.42, 0.4), Vector3(0, n * 40, 0), Forma.FOSCO, 9)
							f.cil(0.85 - n * 0.24, 0.06, 0.75, p + Vector3(0, 1.85 + n * 0.9, 0), Color(0.93, 0.97, 1.0), Vector3(0, n * 40, 0), Forma.FOSCO, 9)
					else:
						for n in 3:
							f.cil(0.34 - n * 0.07, 0.0, alto * (0.9 - n * 0.2), p + Vector3((n - 1) * 0.42, alto * 0.38, 0), Neve.GELO, Vector3(0, 0, (n - 1) * -16), Forma.METAL, 6)
				1: # costelas de dinossauro e samambaias
					if k % 2 == 0:
						var osso := Color(0.95, 0.9, 0.76)
						f.osso(p, p + Vector3(0, alto, 0) + fora * 0.8, 0.28, 0.22, osso)
						f.osso(p + Vector3(0, alto, 0) + fora * 0.8, p + Vector3(0, alto + 1.4, 0) - fora * 0.6, 0.22, 0.04, osso)
					else:
						for n in 9:
							var g: float = TAU * n / 9.0
							var d := Vector3(cos(g), 0, sin(g))
							f.osso(p, p + d * 0.9 + Vector3(0, 1.1, 0), 0.07, 0.09, Color(0.2, 0.6, 0.2))
							f.osso(p + d * 0.9 + Vector3(0, 1.1, 0), p + d * 1.7 + Vector3(0, 0.6, 0), 0.1, 0.01, Color(0.4, 0.8, 0.25))
				2: # colunas do templo e obeliscos
					if k % 2 == 0:
						f.cil(0.5, 0.42, alto, p + Vector3(0, alto * 0.5, 0), Color(0.93, 0.78, 0.52), Vector3(0, 0, 3 * sin(k)), Forma.FOSCO, 12)
						f.cil(0.44, 0.72, 0.4, p + Vector3(0, alto + 0.15, 0), [Deserto.TURQUESA, Deserto.CORAL][(k / 2) % 2], Vector3.ZERO, Forma.FOSCO, 12)
						f.anel(0.42, 0.56, p + Vector3(0, alto * 0.7, 0), Deserto.OURO, Vector3.ZERO, Forma.METAL)
					else:
						f.cil(0.5, 0.26, alto + 1.0, p + Vector3(0, alto * 0.5 + 0.5, 0), Color(0.88, 0.66, 0.4), Vector3(0, 45, 0), Forma.FOSCO, 4)
						f.cil(0.27, 0.0, 0.6, p + Vector3(0, alto + 1.3, 0), Deserto.OURO, Vector3(0, 45, 0), Forma.METAL, 4)
				3: # torres de luz
					f.cil(0.45, 0.24, alto + 0.6, p + Vector3(0, alto * 0.5 + 0.3, 0), Futuro.BRANCO, Vector3.ZERO, Forma.FOSCO, 14)
					f.anel(0.5, 0.66, p + Vector3(0, alto * 0.6, 0), [Futuro.CIANO, Futuro.ROSA][k % 2], Vector3(14, 0, 10), Forma.BRILHO)
					f.bola(0.42, p + Vector3(0, alto + 0.8, 0), [Futuro.ROSA, Futuro.CIANO][k % 2], Vector3(1, 0.8, 1), Vector3.ZERO, Forma.BRILHO)
			m._cilindro(p.x, p.z, 0.5)
	f.no(m)
	_capim(m, ILHAS[3], 4.6, Color(0.3, 0.66, 0.12), Color(0.66, 0.85, 0.25), 6)
	_capim(m, ILHAS[5], 4.6, Color(0.1, 0.66, 0.6), Color(0.45, 0.6, 0.95), 7)


static func _arena(m: Mundo) -> void:
	var f: Forma = m._forma()
	var c := Vector3(ARENA.x, 10.0, ARENA.y)
	_mostrador(f, c, 15.6, OURO)
	f.anel(8.4, 8.55, c, OURO, Vector3.ZERO, Forma.METAL)
	# corpo da torre, descendo até a tempestade
	var roxo := Color(0.2, 0.15, 0.36)
	f.cil(14.0, 18.2, 6.0, c - Vector3(0, 3.6, 0), roxo.lightened(0.08), Vector3.ZERO, Forma.FOSCO, 12)
	f.cil(12.0, 13.4, 40.0, c - Vector3(0, 26.4, 0), roxo, Vector3.ZERO, Forma.FOSCO, 12)
	f.anel(13.4, 14.4, c - Vector3(0, 9.0, 0), OURO, Vector3.ZERO, Forma.METAL)
	for i in 18: # janelas acesas
		var a: float = TAU * (i % 9) / 9.0 + 0.35 * (i / 9)
		f.caixa(Vector3(0.9, 2.6, 0.5), c + Vector3(sin(a) * 13.0, -13.0 - 6.0 * (i / 9), cos(a) * 13.0), Boneco.VIOLETA.lightened(0.15), Vector3(0, rad_to_deg(a), 0), 0.0, Forma.BRILHO)
	# coroa gigante em volta da arena (aberta na frente, por onde chega a escada)
	for i in 11:
		var a: float = PI + (i - 5) * 0.44
		var d := Vector3(sin(a), 0, cos(a))
		var alto: float = 9.0 + (5.0 if i % 2 == 1 else 0.0) + (4.0 if i == 5 else 0.0)
		var p: Vector3 = c + d * 18.0
		f.osso(p - Vector3(0, 1.5, 0), p + d * 1.8 + Vector3(0, alto * 0.45, 0), 1.0, 0.75, roxo.lightened(0.1))
		f.osso(p + d * 1.8 + Vector3(0, alto * 0.45, 0), p + d * 0.4 + Vector3(0, alto, 0), 0.75, 0.05, roxo.lightened(0.18))
		f.osso(p - d * 0.9 + Vector3(0, 0.4, 0), p + d * 0.95 + Vector3(0, alto * 0.45, 0), 0.12, 0.09, OURO, Forma.METAL)
		f.bola(0.5, p + d * 0.9 + Vector3(0, alto * 0.45, 0), Boneco.VIOLETA.lightened(0.2), Vector3(0.8, 1.5, 0.8), Vector3.ZERO, Forma.BRILHO)
		m._cilindro(c.x + d.x * 17.4, c.z + d.z * 17.4, 0.9, 5.0)
	# trono: o encosto é um relógio quebrado
	var t: Vector3 = trono()
	for k in 3:
		f.cil(3.4 - k * 0.7, 3.3 - k * 0.7, 0.3, t + Vector3(0, 0.12 + k * 0.28, 0), PEDRA.darkened(0.1 * k), Vector3.ZERO, Forma.FOSCO, 24)
		f.anel(3.2 - k * 0.7, 3.36 - k * 0.7, t + Vector3(0, 0.26 + k * 0.28, 0), OURO, Vector3.ZERO, Forma.METAL)
	f.caixa(Vector3(1.7, 0.9, 1.3), t + Vector3(0, 1.25, -0.4), roxo.lightened(0.12), Vector3.ZERO, 0.12)
	f.caixa(Vector3(1.5, 0.2, 1.2), t + Vector3(0, 1.72, -0.35), Color(0.62, 0.12, 0.36), Vector3.ZERO, 0.08)
	f.cil(1.75, 1.75, 0.3, t + Vector3(0, 3.6, -1.1), OURO, Vector3(90, 0, 0), Forma.METAL, 32)
	f.cil(1.5, 1.5, 0.36, t + Vector3(0, 3.6, -1.08), Color(0.14, 0.1, 0.28), Vector3(90, 0, 0), Forma.FOSCO, 32)
	for i in 12:
		var a: float = TAU * i / 12.0
		f.caixa(Vector3(0.12, 0.4 if i % 3 == 0 else 0.22, 0.08), t + Vector3(sin(a) * 1.24, 3.6 + cos(a) * 1.24, -0.88), OURO, Vector3(0, 0, -rad_to_deg(a)), 0.0, Forma.BRILHO)
	for i in 5:
		f.osso(t + Vector3(-0.7 + i * 0.35, 4.6 - absf(i - 2.0) * 0.2, -0.88), t + Vector3(-0.4 + i * 0.1, 3.4 + 0.2 * (i % 2), -0.87), 0.03, 0.02, Boneco.VIOLETA, Forma.BRILHO)
	for sx: float in [-1.0, 1.0]:
		f.caixa(Vector3(0.36, 1.3, 1.3), t + Vector3(sx * 1.0, 1.7, -0.4), roxo.lightened(0.2), Vector3.ZERO, 0.1)
		f.bola(0.24, t + Vector3(sx * 1.0, 2.45, 0.2), OURO, Vector3.ONE, Vector3.ZERO, Forma.METAL)
		f.osso(t + Vector3(sx * 1.4, 0.9, -1.2), t + Vector3(sx * 2.2, 6.4, -1.3), 0.26, 0.04, OURO, Forma.METAL)
	f.no(m)
	m._cilindro(t.x, t.z - 0.6, 1.3, 6.0)


static func trono() -> Vector3:
	return Vector3(0, 10.0, -69.5)
