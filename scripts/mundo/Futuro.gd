class_name Futuro
extends RefCounted
## Ilhas do Amanhã: ilhas que flutuam sobre um mar de nuvens, com a cidade do futuro ao fundo.

const CAMINHO: Array[Vector2] = [Vector2(0, 58), Vector2(0, 47), Vector2(-4, 38), Vector2(0, 29), Vector2(0, 20), Vector2(0, 10), Vector2(0, -26), Vector2(0, -36), Vector2(0, -68)]
const PRACA := Vector2(0, 38)
const ARENA := Vector2(0, -68)
const CASAS: Array = [[-13.5, 44.0, -90.0, 1], [13.5, 45.0, 90.0, 4], [14.0, 30.0, 70.0, 2]]
## x, z, raio, altura do topo
const ILHAS: Array[Vector4] = [Vector4(0, 40, 22, 1), Vector4(0, 4, 10, 1), Vector4(-27, 2, 10, 3), Vector4(27, -2, 10, 4), Vector4(0, -26, 10, 5), Vector4(0, -68, 17, 3),
	Vector4(-13.4, 3, 1.9, 1.8), Vector4(13.4, 1, 1.9, 2.2), Vector4(0, -11, 2.2, 2.6),
	Vector4(0, 141, 9.5, 1), Vector4(0.8, 128.8, 1.45, 1.4), Vector4(-0.8, 124.8, 1.45, 1.4), Vector4(0, 109, 13, 1), Vector4(-0.8, 93.2, 1.45, 1.2), Vector4(0.8, 89.4, 1.45, 1.2), Vector4(0, 78, 8.5, 1), Vector4(0, 66, 1.7, 1.2)] # a segunda linha é a trilha de chegada
const NUCLEOS: Array[int] = [2, 3, 4] # em quais ilhas ficam
const VAZIO: float = -40.0
const CIANO := Color(0.2, 0.92, 1.0)
const ROSA := Color(1.0, 0.32, 0.68)
const BRANCO := Color(0.93, 0.95, 1.0)
const ROXO := Color(0.4, 0.3, 0.68)

static var _piso: ShaderMaterial
static var ponte: bool = false # a ponte de luz até a arena já existe?


static func na_ilha(x: float, z: float) -> bool:
	return _topo(x, z, 0.0) > VAZIO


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
	if absf(x) < 1.9 and z > 13.5 and z < 18.5:
		return 1.0
	if ponte and absf(x) < 1.9 and z < -35.5 and z > -51.5:
		return lerpf(3.0, 5.0, (z + 51.5) / 16.0)
	return VAZIO


static func nucleo(i: int) -> Vector3:
	var q: Vector4 = ILHAS[NUCLEOS[i]]
	return Vector3(q.x, q.w, q.y)


static func monta(m: Mundo) -> void:
	ponte = false
	_ilhas(m)
	for c: Array in CASAS:
		_casa(m, c[0], c[1], c[2], [ROSA, CIANO, Color(0.55, 0.4, 1.0)][CASAS.find(c)])
	_vila(m)
	_arena(m)
	_cidade(m)
	_natureza(m)


static func _ilhas(m: Mundo) -> void:
	var f: Forma = m._forma()
	for q in ILHAS:
		if q.z > 3.0:
			_gramado(m, q)
		var c := Vector3(q.x, q.w, q.y)
		var r: float = q.z
		f.cil(r + 0.25, r + 0.25, 0.5, c - Vector3(0, 0.29, 0), BRANCO, Vector3.ZERO, Forma.FOSCO, 48)
		f.anel(r + 0.1, r + 0.42, c - Vector3(0, 0.34, 0), CIANO if int(q.z) % 2 == 0 else ROSA, Vector3.ZERO, Forma.BRILHO)
		f.cil(r * 0.72, r + 0.05, r * 0.3, c - Vector3(0, 0.5 + r * 0.15, 0), Color(0.5, 0.42, 0.62), Vector3(0, r * 20, 0), Forma.FOSCO, 13)
		f.cil(r * 0.3, r * 0.7, r * 0.34, c - Vector3(0, 0.5 + r * 0.47, 0), Color(0.4, 0.33, 0.56), Vector3(0, r * 41, 0), Forma.FOSCO, 11)
		f.cil(r * 0.26, r * 0.32, r * 0.16, c - Vector3(0, 0.5 + r * 0.7, 0), BRANCO.darkened(0.25), Vector3.ZERO, Forma.METAL, 16)
		f.cil(r * 0.02, r * 0.2, r * 0.4, c - Vector3(0, 0.5 + r * 0.95, 0), CIANO, Vector3.ZERO, Forma.BRILHO, 12) # motor que segura a ilha no ar
		var s := CylinderShape3D.new()
		s.radius = r + 0.25
		s.height = 2.0
		m._colisor(s, Transform3D(Basis.IDENTITY, c - Vector3(0, 1.0, 0)))
		if r < 3.0:
			f.cil(r - 0.3, r - 0.3, 0.08, c + Vector3(0, 0.0, 0), ROXO, Vector3.ZERO, Forma.FOSCO, 24)
			f.anel(r * 0.45, r * 0.55, c + Vector3(0, 0.02, 0), CIANO, Vector3.ZERO, Forma.BRILHO)
	# ponte branca entre a vila e a ilha do meio
	f.caixa(Vector3(3.8, 0.4, 5.4), Vector3(0, 0.82, 16.0), BRANCO, Vector3.ZERO, 0.1)
	for sx: float in [-1.0, 1.0]:
		f.caixa(Vector3(0.14, 0.12, 5.4), Vector3(sx * 1.75, 1.06, 16.0), CIANO, Vector3.ZERO, 0.0, Forma.BRILHO)
		for k in 3:
			f.cil(0.07, 0.07, 1.0, Vector3(sx * 1.85, 1.5, 14.0 + k * 2.0), BRANCO)
		f.caixa(Vector3(0.12, 0.1, 5.0), Vector3(sx * 1.85, 2.0, 16.0), ROSA, Vector3.ZERO, 0.0, Forma.BRILHO)
		var lado := BoxShape3D.new()
		lado.size = Vector3(0.2, 3.0, 4.6)
		m._colisor(lado, Transform3D(Basis.IDENTITY, Vector3(sx * 1.95, 1.4, 16.0)))
	var piso := BoxShape3D.new()
	piso.size = Vector3(3.8, 1.0, 5.6)
	m._colisor(piso, Transform3D(Basis.IDENTITY, Vector3(0, 0.5, 16.0)))
	f.no(m)
	# mar de nuvens
	var p := PlaneMesh.new()
	p.size = Vector2(800, 800)
	var mat := ShaderMaterial.new()
	mat.shader = load("res://assets/shaders/nuvens.gdshader") as Shader
	var n := MeshInstance3D.new()
	n.mesh = p
	n.material_override = mat
	n.position = Vector3(0, -27, -40)
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.add_child(n)


## Topo da ilha: grama turquesa, trilhas claras e beirada branca.
static func _gramado(m: Mundo, q: Vector4) -> void:
	if _piso == null:
		_piso = ShaderMaterial.new()
		_piso.shader = load("res://assets/shaders/chao.gdshader") as Shader
		for t: Array in [["grama", "grama"], ["terra", "terra"], ["areia", "areia"], ["rocha", "pedra"], ["calcada", "paralelepipedo"]]:
			_piso.set_shader_parameter(t[0], load("res://assets/texturas/%s.jpg" % t[1]))
		_piso.set_shader_parameter("tom1", Vector3(0.25, 1.25, 1.5))
		_piso.set_shader_parameter("tom2", Vector3(0.75, 1.55, 1.9))
		_piso.set_shader_parameter("tom_calcada", Vector3(1.75, 1.65, 2.1))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_normal(Vector3.UP)
	var aneis: int = int(q.z / 0.75)
	var r: float = q.z - 0.55
	for k in aneis + 1:
		for i in 65:
			var a: float = TAU * i / 64.0
			var p := Vector2(q.x + cos(a) * r * k / aneis, q.y + sin(a) * r * k / aneis)
			var trilha: float = 1.0 - smoothstep(1.3, 2.4, Mundo.perto_caminho(p))
			for n in 3:
				var c: Vector3 = nucleo(n)
				trilha = maxf(trilha, 1.0 - smoothstep(3.0, 4.2, p.distance_to(Vector2(c.x, c.z))))
			for casa: Array in CASAS:
				trilha = maxf(trilha, 1.0 - smoothstep(3.4, 4.6, p.distance_to(Vector2(casa[0], casa[1]))))
			trilha = maxf(trilha, 1.0 - smoothstep(16.0, 17.5, p.distance_to(ARENA)))
			st.set_color(Color(0, 0, 0, trilha))
			st.add_vertex(Vector3(p.x, q.w + 0.012, p.y))
	for k in aneis:
		for i in 64:
			var o: int = k * 65 + i
			for v: int in [o, o + 65, o + 66, o, o + 66, o + 1]:
				st.add_index(v)
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = _piso
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.add_child(mi)


## Casa-cápsula: cúpula branca com faixa colorida e janelas redondas acesas.
static func _casa(m: Mundo, x: float, z: float, giro: float, cor: Color) -> void:
	var f := Forma.new()
	f.cil(3.5, 3.3, 0.5, Vector3(0, 0.2, 0), BRANCO.darkened(0.25), Vector3.ZERO, Forma.METAL, 28)
	f.bola(3.1, Vector3(0, 0.9, 0), BRANCO, Vector3(1, 1.1, 1))
	f.anel(2.95, 3.3, Vector3(0, 1.0, 0), cor, Vector3.ZERO, Forma.BRILHO)
	f.anel(1.75, 2.15, Vector3(0, 3.55, 0), cor.darkened(0.25))
	f.caixa(Vector3(1.9, 2.4, 1.2), Vector3(0, 1.4, -2.75), cor.darkened(0.2), Vector3.ZERO, 0.35)
	f.caixa(Vector3(1.4, 2.0, 1.22), Vector3(0, 1.3, -2.8), Color(1.0, 0.9, 0.65), Vector3.ZERO, 0.3, Forma.BRILHO)
	for a: float in [-1.1, -0.45, 0.45, 1.1]:
		var d := Vector3(sin(a + PI) * 1.0, 0.45, cos(a + PI)).normalized() if absf(a) > 0.8 else Vector3(sin(a * 2.0), 0.5, cos(a)).normalized()
		f.bola(0.55, Vector3(d.x * 2.75, 0.9 + d.y * 3.0, d.z * 2.75), Color(0.55, 0.95, 1.0), Vector3.ONE, Vector3.ZERO, Forma.BRILHO)
	f.cil(0.07, 0.04, 2.2, Vector3(0.8, 5.0, 0.4), BRANCO.darkened(0.3), Vector3.ZERO, Forma.METAL, 8)
	f.bola(0.2, Vector3(0.8, 6.1, 0.4), cor, Vector3.ONE, Vector3.ZERO, Forma.BRILHO)
	f.anel(0.35, 0.45, Vector3(0.8, 5.6, 0.4), cor, Vector3(20, 0, 10), Forma.BRILHO)
	var n: MeshInstance3D = f.no(m)
	n.position = Mundo.no_chao(x, z)
	n.rotation_degrees.y = giro
	m._cilindro(x, z, 3.3, 5.0)


static func _poste(f: Forma, p: Vector3, cor: Color) -> void:
	f.cil(0.22, 0.14, 0.3, p + Vector3(0, 0.12, 0), BRANCO.darkened(0.3))
	f.osso(p, p + Vector3(0, 2.9, 0), 0.07, 0.05, BRANCO)
	f.anel(0.24, 0.36, p + Vector3(0, 3.2, 0), cor, Vector3(90, 0, 0), Forma.BRILHO)
	f.bola(0.13, p + Vector3(0, 3.2, 0), Color(1, 0.95, 0.85), Vector3.ONE, Vector3.ZERO, Forma.BRILHO)


static func _vila(m: Mundo) -> void:
	var f: Forma = m._forma()
	var c: Vector3 = Mundo.no_chao(PRACA.x, PRACA.y)
	f.cil(7.6, 7.6, 0.1, c, BRANCO.darkened(0.12), Vector3.ZERO, Forma.FOSCO, 40)
	for r: Array in [[7.1, 7.4, CIANO], [4.4, 4.6, ROSA], [2.3, 2.5, CIANO]]:
		f.anel(r[0], r[1], c + Vector3(0, 0.0, 0), r[2], Vector3.ZERO, Forma.BRILHO)
	for i in 12: # praça em forma de relógio
		var a: float = TAU * i / 12.0
		f.caixa(Vector3(0.24, 0.05, 1.3 if i % 3 == 0 else 0.7), c + Vector3(sin(a) * 5.8, 0.06, cos(a) * 5.8), ROXO, Vector3(0, rad_to_deg(a), 0), 0.0)
	f.cil(1.35, 1.15, 0.9, c + Vector3(0, 0.45, 0), BRANCO.darkened(0.1), Vector3.ZERO, Forma.FOSCO, 24)
	f.anel(1.05, 1.25, c + Vector3(0, 0.92, 0), CIANO, Vector3.ZERO, Forma.BRILHO)
	m._cilindro(PRACA.x, PRACA.y, 1.4, 4.0)
	for p: Array in [[-7.6, 31.5, 0], [7.6, 31.5, 1], [-7.6, 45.0, 1], [7.6, 45.0, 0], [-3.4, 20.5, 0], [3.4, 20.5, 1], [-3.4, 11.4, 1], [3.4, 11.4, 0]]:
		_poste(f, Mundo.no_chao(p[0], p[1]), [CIANO, ROSA][p[2]])
		m._cilindro(p[0], p[1], 0.22)
	# banca do robô cozinheiro
	var b: Vector3 = Mundo.no_chao(-9.4, 34.0)
	f.caixa(Vector3(1.3, 1.0, 3.2), b + Vector3(0, 0.5, 0), BRANCO, Vector3.ZERO, 0.2)
	f.caixa(Vector3(1.4, 0.1, 3.3), b + Vector3(0, 1.02, 0), ROSA, Vector3.ZERO, 0.04)
	for k in 4:
		f.cil(0.22, 0.3, 0.22, b + Vector3(0, 1.18, -1.1 + k * 0.75), [CIANO, ROSA, Color(1, 0.8, 0.25), Color(0.5, 1.0, 0.5)][k], Vector3.ZERO, Forma.BRILHO, 12)
	for sz: float in [-1.5, 1.5]:
		f.osso(b + Vector3(-0.5, 0, sz), b + Vector3(-0.5, 2.7, sz), 0.07, 0.07, BRANCO.darkened(0.2))
	for k in 6:
		f.caixa(Vector3(2.0, 0.12, 0.62), b + Vector3(0.1, 2.75, -1.55 + k * 0.62), ROSA if k % 2 == 0 else BRANCO, Vector3(0, 0, -10), 0.04)
	m._cilindro(-9.4, 33.2, 0.9, 2.5)
	m._cilindro(-9.4, 34.8, 0.9, 2.5)
	f.no(m)


static func _arena(m: Mundo) -> void:
	var f: Forma = m._forma()
	var c: Vector3 = Mundo.no_chao(ARENA.x, ARENA.y)
	f.cil(14.6, 14.6, 0.1, c, Color(0.32, 0.28, 0.5), Vector3.ZERO, Forma.FOSCO, 56)
	for r: Array in [[14.2, 14.5, ROSA], [9.0, 9.2, CIANO], [3.4, 3.6, ROSA]]:
		f.anel(r[0], r[1], c, r[2], Vector3.ZERO, Forma.BRILHO)
	for i in 12: # mostrador do Grande Relógio
		var a: float = TAU * i / 12.0
		f.caixa(Vector3(0.4, 0.05, 2.6 if i % 3 == 0 else 1.4), c + Vector3(sin(a) * 11.6, 0.06, cos(a) * 11.6), BRANCO, Vector3(0, rad_to_deg(a), 0), 0.0)
		if i % 12 == 0:
			continue
		var p: Vector3 = c + Vector3(sin(a) * 15.8, 0, cos(a) * 15.8)
		f.cil(0.6, 0.35, 4.2, p + Vector3(0, 2.1, 0), BRANCO.darkened(0.15), Vector3(0, i * 30, 0), Forma.FOSCO, 5)
		f.cil(0.0, 0.34, 0.5, p + Vector3(0, 4.6, 0), [CIANO, ROSA][i % 2], Vector3.ZERO, Forma.BRILHO, 5)
		f.cil(0.34, 0.0, 0.9, p + Vector3(0, 5.3, 0), [CIANO, ROSA][i % 2], Vector3.ZERO, Forma.BRILHO, 5)
		m._cilindro(p.x, p.z, 0.65)
	f.no(m)


## Torres ao longe, saindo das nuvens, e ilhazinhas com jardins.
static func _cidade(m: Mundo) -> void:
	var f := Forma.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 2050
	for i in 46:
		var a: float = rng.randf_range(-PI, PI)
		var d: float = rng.randf_range(125, 235)
		var p := Vector3(sin(a) * d, -30, -30 - cos(a) * d)
		if p.distance_to(Vector3(-52, -30, -205)) < 34.0 or (p.z > 50.0 and absf(p.x) < 60.0): # deixa a torre da Rainha à vista e a trilha livre
			continue
		var h: float = rng.randf_range(34, 96) * (1.0 if p.z < 0.0 else 0.7)
		var r: float = rng.randf_range(4.0, 8.5)
		var cor: Color = [Color(0.42, 0.36, 0.72), Color(0.3, 0.4, 0.74), Color(0.6, 0.38, 0.7), Color(0.8, 0.74, 0.95)][i % 4]
		var luz: Color = [CIANO, ROSA, Color(1.0, 0.8, 0.4)][i % 3]
		var topo := p + Vector3(0, h, 0)
		match i % 3:
			0:
				f.cil(r, r * 0.62, h, p + Vector3(0, h * 0.5, 0), cor, Vector3.ZERO, Forma.FOSCO, 10)
				f.bola(r * 0.72, topo, cor.lightened(0.2), Vector3(1, 0.6, 1))
				f.anel(r * 0.95, r * 1.25, topo - Vector3(0, h * 0.12, 0), luz, Vector3.ZERO, Forma.BRILHO)
			1:
				f.caixa(Vector3(r * 1.5, h, r * 1.5), p + Vector3(0, h * 0.5, 0), cor, Vector3(0, i * 17, 0), 0.0)
				f.caixa(Vector3(r, h * 0.25, r), topo + Vector3(0, h * 0.1, 0), cor.lightened(0.12), Vector3(0, i * 17, 0), 0.0)
				f.cil(0.4, 0.1, h * 0.22, topo + Vector3(0, h * 0.3, 0), luz, Vector3.ZERO, Forma.BRILHO, 5)
			2:
				f.cil(r * 0.5, r * 0.5, h, p + Vector3(0, h * 0.5, 0), cor, Vector3.ZERO, Forma.FOSCO, 9)
				f.cil(r * 0.6, r * 1.8, r * 0.7, topo, cor.lightened(0.18), Vector3.ZERO, Forma.FOSCO, 14)
				f.anel(r * 1.6, r * 1.95, topo + Vector3(0, r * 0.35, 0), luz, Vector3.ZERO, Forma.BRILHO)
		for k in 5: # fileiras de janelas viradas para as ilhas
			var frente: Vector3 = -Vector3(p.x, 0, p.z + 30).normalized()
			f.caixa(Vector3(r * 0.7, 0.9, 0.5), p + Vector3(0, h * (0.42 + k * 0.1), 0) + frente * r * (1.02 if i % 3 != 2 else 0.52), luz.lerp(Color.WHITE, 0.35), Vector3(0, rad_to_deg(atan2(frente.x, frente.z)), 0), 0.0, Forma.BRILHO)
	f.cil(16.0, 11.0, 30.0, Vector3(-52, -19, -205), Color(0.2, 0.15, 0.33), Vector3.ZERO, Forma.FOSCO, 8) # pé da torre da Rainha
	f.no(m, false)


static func _livre(m: Mundo, p: Vector2, folga: float, trilha: float) -> bool:
	if Mundo.perto_caminho(p) < trilha or p.distance_to(PRACA) < 8.4 + folga or p.distance_to(ARENA) < 19.0:
		return false
	for i in 3:
		var c: Vector3 = nucleo(i)
		if p.distance_to(Vector2(c.x, c.z)) < 5.6 + folga:
			return false
	if folga > 1.0: # árvore não tampa a vista de quem vai saltar para as outras ilhas
		for i in NUCLEOS:
			var ate := Vector2(ILHAS[i].x, ILHAS[i].y)
			if p.distance_to(Geometry2D.get_closest_point_to_segment(p, Vector2(0, 4), ate)) < 4.2:
				return false
	for i in ILHAS: # longe da beirada
		var d: float = p.distance_to(Vector2(i.x, i.y))
		if d < i.z + 0.5 and d > i.z - 0.6 - folga * 0.4:
			return false
	for o in m.obstaculos:
		if p.distance_to(Vector2(o.x, o.y)) < o.z + folga:
			return false
	return na_ilha(p.x, p.y)


static func _natureza(m: Mundo) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 404
	var troncos: Array[Transform3D] = []
	var copas: Array[Transform3D] = []
	var cores: Array[Color] = []
	var tons: Array[Color] = [Color(1.0, 0.5, 0.76), Color(0.3, 0.92, 0.88), Color(0.72, 0.55, 1.0), Color(1.0, 0.68, 0.45)]
	for i in 900:
		if troncos.size() >= 34:
			break
		var p := Vector2(rng.randf_range(-38, 38), rng.randf_range(-37, 62))
		if not _livre(m, p, 1.7, 3.6) or p.y > 53.0 and absf(p.x) < 5.0:
			continue
		var h: float = rng.randf_range(2.2, 3.4)
		var y: float = Mundo.altura(p.x, p.y)
		troncos.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(h * 0.16, h * 0.9, h * 0.16)), Vector3(p.x, y + h * 0.6, p.y)))
		var cor: Color = tons[rng.randi() % 4]
		for k in 4:
			var o := Vector3(rng.randf_range(-1, 1), rng.randf_range(-0.2, 0.7), rng.randf_range(-1, 1)) * h * 0.3
			copas.append(Mundo._solta(Vector3(p.x, y + h * 1.3, p.y) + o, h * rng.randf_range(0.38, 0.5), rng))
			cores.append(cor.darkened(rng.randf() * 0.18))
		m._cilindro(p.x, p.y, h * 0.16)
	var casca: StandardMaterial3D = Mundo._casca()
	casca.albedo_color = Color(0.92, 0.88, 1.0)
	m._copias(Mundo._tronco(), casca, troncos, [], 0.0, true)
	m._copias(Mundo._copa(), Mundo._folha("galho", 0.03, 2.1), copas, cores, 0.0, true)
	var mat: ShaderMaterial = Mundo._folha("capim", 0.16, 1.9)
	for q in ILHAS:
		if q.z < 3.0:
			continue
		var tufos: Array[Transform3D] = []
		var flores: Array[Transform3D] = []
		var ct: Array[Color] = []
		var cf: Array[Color] = []
		for i in int(q.z * q.z * 1.3):
			var p := Vector2(q.x, q.y) + Vector2.from_angle(rng.randf() * TAU) * sqrt(rng.randf()) * (q.z - 0.9)
			if not _livre(m, p, 0.0, 2.4):
				continue
			if i % 5 == 0:
				flores.append(Mundo._solta(Vector3(p.x, q.w, p.y), rng.randf_range(0.8, 1.4), rng))
				cf.append([CIANO, ROSA, Color(1, 0.9, 0.4), Color(0.8, 0.6, 1.0)][rng.randi() % 4])
			else:
				tufos.append(Mundo._solta(Vector3(p.x, q.w - 0.06, p.y), rng.randf_range(0.45, 0.95), rng))
				ct.append(Color(0.1, 0.66, 0.6).lerp(Color(0.45, 0.6, 0.95), rng.randf()))
		m._copias(Mundo._tufo(), mat, tufos, ct, 60.0, false)
		m._copias(Mundo._flor(), Forma.material(Forma.FOSCO), flores, cf, 46.0, false)
