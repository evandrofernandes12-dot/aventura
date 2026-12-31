class_name Forma
extends RefCounted
## Junta muitas peças coloridas numa malha só (poucas chamadas de desenho = jogo leve no celular).
## Uso: var f := Forma.new(); f.bola(...); f.caixa(...); f.no(pai)

enum { FOSCO, METAL, BRILHO, CENA, NEON }

class Grupo:
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var c := PackedColorArray()
	var i := PackedInt32Array()

static var _prim: Dictionary = {}
static var _mats: Dictionary = {}
var _g: Dictionary = {}
var padrao: int = FOSCO # CENA = construção com textura de pedra/reboco por cima da cor


static func material(grupo: int) -> StandardMaterial3D:
	if not _mats.has(grupo):
		var m := StandardMaterial3D.new()
		m.vertex_color_use_as_albedo = true
		m.vertex_color_is_srgb = true
		m.roughness = 0.82
		m.metallic_specular = 0.3
		if grupo == METAL:
			m.roughness = 0.32
			m.metallic = 0.25
			m.metallic_specular = 0.8
		elif grupo == BRILHO:
			m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			m.albedo_color = Color(1.15, 1.15, 1.15)
			m.disable_fog = true
		elif grupo == NEON: # luz que guarda a cor
			m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			m.albedo_color = Color(0.92, 0.92, 0.92)
			m.disable_fog = true
		elif grupo == CENA:
			m.roughness = 0.95
			m.metallic_specular = 0.15
			m.albedo_texture = load("res://assets/texturas/detalhe.jpg") as Texture2D
			m.uv1_triplanar = true
			m.uv1_world_triplanar = true
			m.uv1_scale = Vector3.ONE * 0.45
		_mats[grupo] = m
	return _mats[grupo] as StandardMaterial3D


func _poe(p: Array, xf: Transform3D, cor: Color, grupo: int) -> void:
	if grupo == FOSCO:
		grupo = padrao
	if not _g.has(grupo):
		_g[grupo] = Grupo.new()
	if grupo != BRILHO and grupo != NEON:
		var cinza: float = cor.get_luminance()
		cor = Color(cinza, cinza * 0.97, cinza * 0.92).lerp(cor, 0.45) * 0.72
		cor.a = 1.0
	elif grupo == BRILHO: # luz fraca, que guarda a cor em vez de estourar em branco
		cor = Color(cor.r * cor.r, cor.g * cor.g, cor.b * cor.b).lerp(cor, 0.45)
	var g: Grupo = _g[grupo]
	var base: int = g.v.size()
	g.v.append_array(xf * (p[0] as PackedVector3Array))
	g.n.append_array(Transform3D(xf.basis, Vector3.ZERO) * (p[1] as PackedVector3Array))
	var cs := PackedColorArray()
	cs.resize((p[0] as PackedVector3Array).size())
	cs.fill(cor)
	g.c.append_array(cs)
	for k: int in (p[2] as PackedInt32Array):
		g.i.append(base + k)


static func _de_malha(m: PrimitiveMesh, escala: Vector3 = Vector3.ONE) -> Array:
	var a: Array = m.get_mesh_arrays()
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var n: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
	if escala != Vector3.ONE:
		for k in v.size():
			v[k] = v[k] * escala
			n[k] = (n[k] / escala).normalized()
	return [v, n, a[Mesh.ARRAY_INDEX]]


static func _gira(pos: Vector3, rot: Vector3) -> Transform3D:
	return Transform3D(Basis.from_euler(rot * (PI / 180.0)), pos)


func bola(r: float, pos: Vector3, cor: Color, escala: Vector3 = Vector3.ONE, rot: Vector3 = Vector3.ZERO, grupo: int = FOSCO) -> void:
	var ch: Array = ["b", r, escala]
	if not _prim.has(ch):
		var m := SphereMesh.new()
		m.radius = r
		m.height = r * 2.0
		m.radial_segments = 20 if r > 0.2 else (12 if r > 0.07 else 8)
		m.rings = 11 if r > 0.2 else (6 if r > 0.07 else 4)
		_prim[ch] = _de_malha(m, escala)
	_poe(_prim[ch], _gira(pos, rot), cor, grupo)


func cil(baixo: float, topo: float, h: float, pos: Vector3, cor: Color, rot: Vector3 = Vector3.ZERO, grupo: int = FOSCO, lados: int = 14) -> void:
	_poe(_cil(baixo, topo, h, lados), _gira(pos, rot), cor, grupo)


static func _cil(baixo: float, topo: float, h: float, lados: int) -> Array:
	var ch: Array = ["c", baixo, topo, h, lados]
	if not _prim.has(ch):
		var m := CylinderMesh.new()
		m.bottom_radius = baixo
		m.top_radius = topo
		m.height = h
		m.radial_segments = lados
		m.rings = 1
		_prim[ch] = _de_malha(m)
	return _prim[ch]


## Membro arredondado de `a` até `b`, com grossura diferente em cada ponta.
func osso(a: Vector3, b: Vector3, ra: float, rb: float, cor: Color, grupo: int = FOSCO) -> void:
	var d: Vector3 = b - a
	if d.length() > 0.001:
		var y: Vector3 = d.normalized()
		var x: Vector3 = y.cross(Vector3.RIGHT if absf(y.x) < 0.9 else Vector3.FORWARD).normalized()
		_poe(_cil(ra, rb, snappedf(d.length(), 0.001), 12), Transform3D(Basis(x, y, x.cross(y)), (a + b) * 0.5), cor, grupo)
	bola(ra, a, cor, Vector3.ONE, Vector3.ZERO, grupo)
	bola(rb, b, cor, Vector3.ONE, Vector3.ZERO, grupo)


func anel(dentro: float, fora: float, pos: Vector3, cor: Color, rot: Vector3 = Vector3.ZERO, grupo: int = FOSCO) -> void:
	var ch: Array = ["a", dentro, fora]
	if not _prim.has(ch):
		var m := TorusMesh.new()
		m.inner_radius = dentro
		m.outer_radius = fora
		m.rings = 20 if fora < 0.7 else 32 if fora < 3.0 else 64
		m.ring_segments = 8 if fora < 3.0 else 4
		_prim[ch] = _de_malha(m)
	_poe(_prim[ch], _gira(pos, rot), cor, grupo)


func prisma(tam: Vector3, pos: Vector3, cor: Color, rot: Vector3 = Vector3.ZERO, grupo: int = FOSCO) -> void:
	var ch: Array = ["p", tam]
	if not _prim.has(ch):
		var m := PrismMesh.new()
		m.size = tam
		_prim[ch] = _de_malha(m)
	_poe(_prim[ch], _gira(pos, rot), cor, grupo)


## Caixa de cantos arredondados (raio < 0 = automático; 0 = cantos vivos).
func caixa(tam: Vector3, pos: Vector3, cor: Color, rot: Vector3 = Vector3.ZERO, raio: float = -1.0, grupo: int = FOSCO) -> void:
	var r: float = raio if raio >= 0.0 else minf(tam.x, minf(tam.y, tam.z)) * 0.25
	var simples: bool = padrao == CENA or r < 0.03 # cenário e peças finas: só um chanfro
	var ch: Array = ["x", tam, r, simples]
	if not _prim.has(ch):
		if r <= 0.0:
			var m := BoxMesh.new()
			m.size = tam
			_prim[ch] = _de_malha(m)
		else:
			_prim[ch] = _arredondada(tam, r, simples)
	_poe(_prim[ch], _gira(pos, rot), cor, grupo)


static func _arredondada(tam: Vector3, r: float, simples: bool) -> Array:
	var h: Vector3 = tam * 0.5
	r = minf(r, minf(h.x, minf(h.y, h.z)) * 0.98)
	var miolo: Vector3 = h - Vector3(r, r, r)
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var ix := PackedInt32Array()
	for f: Array in [[Vector3.RIGHT, Vector3.UP, Vector3.BACK], [Vector3.LEFT, Vector3.BACK, Vector3.UP],
			[Vector3.UP, Vector3.BACK, Vector3.RIGHT], [Vector3.DOWN, Vector3.RIGHT, Vector3.BACK],
			[Vector3.BACK, Vector3.RIGHT, Vector3.UP], [Vector3.FORWARD, Vector3.UP, Vector3.RIGHT]]:
		var fn: Vector3 = f[0]
		var u: Vector3 = f[1]
		var w: Vector3 = f[2]
		var su: Array[float] = _cortes(absf(u.dot(h)), r, simples)
		var sw: Array[float] = _cortes(absf(w.dot(h)), r, simples)
		var base: int = v.size()
		for a: float in su:
			for b: float in sw:
				var p: Vector3 = fn * absf(fn.dot(h)) + u * a + w * b
				var c: Vector3 = p.clamp(-miolo, miolo)
				var d: Vector3 = (p - c).normalized()
				v.append(c + d * r)
				n.append(d)
		var k: int = sw.size()
		for i in su.size() - 1:
			for j in k - 1:
				var q: int = base + i * k + j
				ix.append_array(PackedInt32Array([q, q + 1, q + k + 1, q, q + k + 1, q + k]))
	return [v, n, ix]


static func _cortes(meio: float, r: float, simples: bool) -> Array[float]:
	var m: float = meio - r
	if simples:
		return [-meio + r * 0.3, -m, m, meio - r * 0.3]
	return [-meio, -m - r * 0.42, -m, m, m + r * 0.42, meio]


## Pedra lapidada (faces retas). Três formatos.
func pedra(modelo: int, escala: Vector3, pos: Vector3, cor: Color, rot: Vector3 = Vector3.ZERO, grupo: int = FOSCO) -> void:
	var ch: Array = ["r", modelo, escala]
	if not _prim.has(ch):
		_prim[ch] = faz_pedra(modelo, escala)
	_poe(_prim[ch], _gira(pos, rot), cor, grupo)


static func faz_pedra(modelo: int, escala: Vector3) -> Array:
	var ruido := FastNoiseLite.new()
	ruido.seed = 11 + modelo * 7
	ruido.frequency = 0.75
	var achata: Vector3 = [Vector3(1.0, 0.8, 0.85), Vector3(1.0, 1.05, 0.9), Vector3(1.0, 0.65, 1.15)][modelo % 3] * escala
	var grade: Array[PackedVector3Array] = []
	for l in 7:
		var linha := PackedVector3Array()
		for c in 10:
			var p := Vector3(sin(PI * l / 6.0) * cos(TAU * c / 10.0), cos(PI * l / 6.0), sin(PI * l / 6.0) * sin(TAU * c / 10.0))
			linha.append(p * (1.0 + ruido.get_noise_3dv(p * 1.6) * 0.55) * achata)
		grade.append(linha)
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var ix := PackedInt32Array()
	for l in 6:
		for c in 10:
			var d: int = (c + 1) % 10
			for t: Array in [[grade[l][c], grade[l + 1][d], grade[l][d]], [grade[l][c], grade[l + 1][c], grade[l + 1][d]]]:
				var nn: Vector3 = ((t[2] as Vector3) - (t[0] as Vector3)).cross((t[1] as Vector3) - (t[0] as Vector3))
				if nn.length_squared() < 1e-9:
					continue
				nn = nn.normalized()
				for p: Vector3 in t:
					ix.append(v.size())
					v.append(p)
					n.append(nn)
	return [v, n, ix]


func malha() -> ArrayMesh:
	var m := ArrayMesh.new()
	for grupo: int in _g:
		var g: Grupo = _g[grupo]
		var a: Array = []
		a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = g.v
		a[Mesh.ARRAY_NORMAL] = g.n
		a[Mesh.ARRAY_COLOR] = g.c
		a[Mesh.ARRAY_INDEX] = g.i
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
		m.surface_set_material(m.get_surface_count() - 1, material(grupo))
	return m


## Cria o nó com tudo o que foi juntado.
func no(pai: Node3D, sombra: bool = true) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = malha()
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if sombra else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pai.add_child(mi)
	return mi
