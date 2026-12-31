class_name Multi
extends RefCounted
## Os heróis multiversais: armas, enfeites e efeitos de cada um.

const CIANO := Color(0.12, 0.72, 0.95)
const ROSA := Color(0.95, 0.09, 0.2) # vermelho dos naipes de copas e ouros
const RAIO := Color(0.55, 0.78, 1.0) # raio azulado, frio


static func equipa(b: Boneco) -> void:
	match b.quem:
		"valete": _valete(b)
		"trovao": _trovao(b)
		"flamejante": _flamejante(b)
		"mago": _mago(b)


static func chama(pai: Node3D, pos: Vector3, larg: float, alt: float, semente: float = 0.0, rot: Vector3 = Vector3.ZERO, cores: Array = []) -> MeshInstance3D:
	var q := QuadMesh.new()
	q.center_offset = Vector3(0, 0.5, 0)
	var m := ShaderMaterial.new()
	m.shader = load("res://assets/shaders/chama.gdshader")
	m.set_shader_parameter("semente", semente)
	if cores.size() == 3:
		m.set_shader_parameter("fora", cores[0])
		m.set_shader_parameter("meio", cores[1])
		m.set_shader_parameter("miolo", cores[2])
	var n := MeshInstance3D.new()
	n.mesh = q
	n.material_override = m
	n.position = pos
	n.rotation_degrees = rot
	n.scale = Vector3(larg, alt, larg)
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pai.add_child(n)
	return n


static func halo(pai: Node3D, pos: Vector3, tam: float, cor: Color, forca: float = 0.6) -> MeshInstance3D:
	var m := ShaderMaterial.new()
	m.shader = load("res://assets/shaders/halo.gdshader")
	m.set_shader_parameter("cor", cor)
	m.set_shader_parameter("forca", forca)
	var n := MeshInstance3D.new()
	n.mesh = QuadMesh.new()
	n.material_override = m
	n.position = pos
	n.scale = Vector3.ONE * tam
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pai.add_child(n)
	return n


## Raio em ziguezague de `a` até `b`.
static func raio(f: Forma, a: Vector3, b: Vector3, grosso: float, semente: int, cor: Color = RAIO, galhos: int = 2) -> void:
	var r := RandomNumberGenerator.new()
	r.seed = semente
	var n: int = 7
	var p: Vector3 = a
	var tam: float = a.distance_to(b)
	for i in n:
		var u: float = (i + 1.0) / n
		var q: Vector3 = a.lerp(b, u)
		if i < n - 1:
			q += Vector3(r.randf_range(-1, 1), r.randf_range(-1, 1), r.randf_range(-1, 1)) * tam * 0.085
		var g: float = grosso * (1.0 - 0.6 * u)
		f.osso(p, q, g * 1.2, g, Color(0.78, 0.92, 1.0), Forma.BRILHO)
		if galhos > 0 and i in [2, 4]:
			raio(f, q, q + (b - a).normalized().rotated(Vector3(0.3, 0.2, 1).normalized(), 0.9 if i == 2 else -0.8) * tam * 0.3, g * 0.6, semente + i, cor, 0)
		p = q


# ---------------------------------------------------------------- Valete Neon

static func naipe(f: Forma, qual: int, t: float, z: float, cor: Color) -> void:
	var fino := Vector3(1, 1, 0.12)
	match qual:
		0: # ouros
			f.caixa(Vector3(t * 1.25, t * 1.25, 0.004), Vector3(0, 0, z), cor, Vector3(0, 0, 45), 0.0, Forma.NEON)
		1, 2: # copas e espadas
			var s: float = 1.0 if qual == 1 else -1.0
			for sx: float in [-1.0, 1.0]:
				f.bola(t * 0.5, Vector3(sx * t * 0.42, s * t * 0.3, z), cor, fino, Vector3.ZERO, Forma.NEON)
			f.prisma(Vector3(t * 1.72, t * 1.25, 0.005), Vector3(0, -s * t * 0.5, z), cor, Vector3(0, 0, 180 if s > 0 else 0), Forma.NEON)
			if qual == 2:
				f.prisma(Vector3(t * 0.6, t * 0.8, 0.005), Vector3(0, -t * 0.75, z), cor, Vector3.ZERO, Forma.NEON)
		3: # paus
			for q: Vector3 in [Vector3(0, 0.55, 0), Vector3(-0.5, -0.15, 0), Vector3(0.5, -0.15, 0)]:
				f.bola(t * 0.5, q * t + Vector3(0, 0, z), cor, fino, Vector3.ZERO, Forma.NEON)
			f.prisma(Vector3(t * 0.6, t * 1.1, 0.005), Vector3(0, -t * 0.55, z), cor, Vector3.ZERO, Forma.NEON)


static func carta(pai: Node3D, qual: int, pos: Vector3, rot: Vector3, tam: float = 1.0, com_halo: bool = true) -> Node3D:
	var n := Node3D.new()
	n.position = pos
	n.rotation_degrees = rot
	n.scale = Vector3.ONE * tam
	pai.add_child(n)
	var cor: Color = ROSA if qual < 2 else CIANO
	var f := Forma.new()
	f.caixa(Vector3(0.15, 0.215, 0.006), Vector3.ZERO, cor, Vector3.ZERO, 0.0, Forma.NEON)
	f.caixa(Vector3(0.134, 0.199, 0.009), Vector3.ZERO, Color(0.05, 0.04, 0.12), Vector3.ZERO, 0.0)
	for z: float in [-0.0055, 0.0055]:
		naipe(f, qual, 0.045, z, cor)
	f.no(n, false)
	if com_halo:
		halo(n, Vector3.ZERO, 0.5, cor, 0.35)
	return n


static func _valete(b: Boneco) -> void:
	b.espada = Node3D.new()
	b.espada.rotation_degrees.x = -90.0
	(b._punho["D"] as Node3D).add_child(b.espada)
	var f := Forma.new()
	var metal := Color(0.1, 0.1, 0.16)
	f.cil(0.021, 0.021, 0.34, Vector3.ZERO, metal, Vector3.ZERO, Forma.METAL)
	for s: float in [-1.0, 1.0]:
		var cor: Color = CIANO if s > 0 else ROSA
		var aco := Color(0.36, 0.38, 0.42)
		f.cil(0.029, 0.024, 0.06, Vector3(0, s * 0.19, 0), aco, Vector3.ZERO, Forma.METAL)
		f.cil(0.011, 0.011, 0.56, Vector3(0, s * 0.49, 0), cor, Vector3.ZERO, Forma.NEON) # a luz fica presa entre três hastes de aço
		for k in 3:
			var q := Vector3(cos(TAU * k / 3.0), 0, sin(TAU * k / 3.0)) * 0.02
			f.osso(Vector3(0, s * 0.2, 0) + q, Vector3(0, s * 0.8, 0) + q, 0.0065, 0.0065, metal, Forma.METAL)
			f.anel(0.013, 0.03, Vector3(0, s * (0.34 + 0.15 * k), 0), aco, Vector3.ZERO, Forma.METAL)
		f.cil(0.031, 0.026, 0.09, Vector3(0, s * 0.81, 0), aco, Vector3(0, 0, 0 if s > 0 else 180), Forma.METAL)
		f.cil(0.026, 0.004, 0.08, Vector3(0, s * 0.89, 0), aco, Vector3(0, 0, 0 if s > 0 else 180), Forma.METAL, 6)
		halo(b.espada, Vector3(0, s * 0.5, 0), 0.6, cor, 0.2)
	f.no(b.espada)


# ---------------------------------------------------------------- Trovão

static func _trovao(b: Boneco) -> void:
	pass


## Funil de vento com a ponta no chão.
static func tornado(pai: Node3D, tam: float = 1.0) -> Node3D:
	var n := Node3D.new()
	n.scale = Vector3.ONE * tam
	pai.add_child(n)
	for i in 3:
		var c := CylinderMesh.new()
		c.top_radius = 1.9 - 0.42 * i
		c.bottom_radius = 0.42 - 0.1 * i
		c.height = 4.2
		c.cap_top = false
		c.cap_bottom = false
		c.radial_segments = 32
		c.rings = 8
		var m := ShaderMaterial.new()
		m.shader = load("res://assets/shaders/vento.gdshader")
		var f := MeshInstance3D.new()
		f.mesh = c
		f.material_override = m
		f.position.y = 2.05
		f.rotation_degrees = Vector3(4 * i, 70 * i, 3)
		f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.add_child(f)
	return n


# ---------------------------------------------------------------- Flamejante

static func _flamejante(b: Boneco) -> void:
	halo(b._topo, Vector3(0, -0.35, 0.3), 1.1, Color(1.0, 0.34, 0.06), 0.14)


static var _pluma: ShaderMaterial


## Troca a cor chapada das penas por brasa viva, com fios.
static func pluma(n: Node) -> void:
	if _pluma == null:
		_pluma = ShaderMaterial.new()
		_pluma.shader = load("res://assets/shaders/pluma.gdshader")
	for m in n.find_children("*", "MeshInstance3D", true, false):
		(m as MeshInstance3D).material_override = _pluma


## Pena de fogo: três camadas, do vermelho ao miolo claro.
static func pena(f: Forma, p: Vector3, d: Vector3, comp: float, larg: float, z: float = 0.0) -> void:
	d = d.normalized()
	var g: float = rad_to_deg(atan2(d.x, -d.y))
	for k in 3:
		var c: float = comp * [1.0, 0.8, 0.52][k]
		f.bola(0.5, p + d * c * 0.5 + Vector3(0, 0, z - 0.02 * k), [Color(0.6, 0.03, 0.02), Color(0.93, 0.26, 0.02), Color(1.0, 0.66, 0.12)][k], Vector3(larg * [1.0, 0.7, 0.36][k], c, 0.03), Vector3(0, 0, g), Forma.NEON)


## Pássaro de fogo (o especial): frente = -Z, asas abertas no plano XY.
static func passaro(pai: Node3D, tam: float = 1.0) -> Node3D:
	var n := Node3D.new()
	n.scale = Vector3.ONE * tam
	pai.add_child(n)
	var f := Forma.new()
	for sx: float in [-1.0, 1.0]:
		var ant := Vector3(sx * 0.2, 0.2, 0)
		for i in 17:
			var u: float = i / 16.0
			var p := Vector3(sx * (0.15 + 2.0 * u), 0.15 + 0.95 * sin(u * 2.0) , 0.0)
			var ab: float = deg_to_rad(lerpf(8.0, 98.0, u * u * 0.9 + 0.1 * u))
			pena(f, p, Vector3(sx * sin(ab), -cos(ab), 0), lerpf(0.75, 1.65, sin(u * 2.2)), 0.26, 0.06)
			pena(f, p, Vector3(sx * sin(ab * 0.85), -cos(ab * 0.85), 0), lerpf(0.4, 0.75, u), 0.2, -0.04)
			f.osso(ant, p, 0.11 - 0.05 * u, 0.1 - 0.05 * u, Color(1.0, 0.6, 0.12), Forma.NEON)
			ant = p
	for i in 7: # cauda
		var a: float = lerpf(-0.42, 0.42, i / 6.0)
		pena(f, Vector3(sin(a) * 0.2, -0.45, 0.05), Vector3(sin(a), -cos(a), 0), 2.0 - 1.2 * absf(a), 0.24, 0.06 - 0.05 * (i % 2))
	f.osso(Vector3(0, -0.5, 0), Vector3(0, 0.35, -0.08), 0.2, 0.27, Color(0.95, 0.4, 0.05), Forma.NEON)
	f.osso(Vector3(0, 0.35, -0.08), Vector3(0, 0.85, -0.18), 0.2, 0.14, Color(1.0, 0.55, 0.1), Forma.NEON)
	f.bola(0.17, Vector3(0, 0.95, -0.24), Color(0.95, 0.42, 0.05), Vector3(0.85, 1, 1.2), Vector3.ZERO, Forma.NEON)
	f.osso(Vector3(0, 0.96, -0.4), Vector3(0, 0.88, -0.6), 0.07, 0.045, Color(1.0, 0.8, 0.25), Forma.NEON) # bico curvo
	f.osso(Vector3(0, 0.88, -0.6), Vector3(0, 0.74, -0.62), 0.045, 0.006, Color(0.75, 0.3, 0.04), Forma.NEON)
	for sx: float in [-1.0, 1.0]:
		f.bola(0.045, Vector3(sx * 0.095, 1.0, -0.385), Color(1.0, 1.0, 0.85), Vector3(1.15, 0.55, 0.6), Vector3(0, 0, sx * 24), Forma.BRILHO)
		f.osso(Vector3(sx * 0.03, 0.99, -0.45), Vector3(sx * 0.19, 1.09, -0.35), 0.026, 0.014, Color(0.5, 0.03, 0.01), Forma.NEON) # sobrancelha brava
		for k in 3:
			pena(f, Vector3(sx * 0.12, 0.92 - 0.07 * k, -0.28), Vector3(sx * 0.8, -0.9, 0), 0.26, 0.09)
	for i in 5:
		var a: float = lerpf(-0.6, 0.6, i / 4.0)
		pena(f, Vector3(sin(a) * 0.07, 1.05, -0.16), Vector3(sin(a), cos(a), 0), 0.62 - 0.25 * absf(a), 0.1)
	for l in 4: # peito em escamas
		for i in 3 + l % 2:
			pena(f, Vector3((i - 1.0 - 0.5 * (l % 2)) * 0.14, 0.42 - 0.2 * l, -0.34 + 0.03 * l), Vector3(0, -1, 0), 0.3, 0.17)
	f.no(n, false)
	pluma(n)
	for i in 14: # chamas que sobem das asas
		var u: float = (i % 7) / 6.0
		var sx: float = -1.0 if i < 7 else 1.0
		chama(n, Vector3(sx * (0.25 + 1.95 * u), 0.1 + 0.95 * sin(u * 2.0), 0.1), 0.8, 1.0, i * 2.3, Vector3(0, 0, -sx * 24.0 * u))
	halo(n, Vector3(0, 0.3, 0.3), 6.5, Color(1.0, 0.35, 0.05), 0.55)
	return n


# ---------------------------------------------------------------- Mago das runas

const JADE := Color(0.12, 1.0, 0.55)
const AMBAR := Color(1.0, 0.72, 0.2)


## Círculo mágico de luz. `modelo` 0 = grande, 1 = de mão.
static func circulo(pai: Node3D, modelo: int, tam: float, cor: Color, gira: float = 0.25, forca: float = 1.0) -> MeshInstance3D:
	var m := ShaderMaterial.new()
	m.shader = load("res://assets/shaders/runa.gdshader")
	m.set_shader_parameter("desenho", load("res://assets/circulo_%s.webp" % ["a", "b", "g"][modelo]))
	m.set_shader_parameter("cor", cor)
	m.set_shader_parameter("gira", gira)
	m.set_shader_parameter("forca", forca)
	var n := MeshInstance3D.new()
	n.mesh = QuadMesh.new()
	n.material_override = m
	n.scale = Vector3.ONE * tam
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pai.add_child(n)
	return n


const TRACOS: Array = [[[0, 1, 0.6, 0], [0.6, 0, -0.6, 0], [-0.6, 0, 0, 1], [-0.6, -0.55, 0.6, -0.55]], [[0, 1, 0.6, 0], [0.6, 0, 0, -1], [0, -1, -0.6, 0], [-0.6, 0, 0, 1], [0, 0.35, 0, -0.35]], [[0.4, 1, -0.3, 0.65], [-0.3, 0.65, -0.55, 0], [-0.55, 0, -0.3, -0.65], [-0.3, -0.65, 0.4, -1], [0, 0, 0.6, 0]], [[-0.5, 1, 0.5, 1], [0.5, 1, -0.5, -1], [-0.5, -1, 0.5, -1], [0.5, -1, -0.5, 1]], [[-0.5, 1, 0.5, 1], [0.5, 1, 0.5, 0.1], [0.5, 0.1, -0.5, 0.1], [-0.5, 0.1, -0.5, 1], [0, 0.1, 0, -1]], [[0, 1, 0.45, 0.75], [0.45, 0.75, 0.6, 0.3], [0.6, 0.3, 0.45, -0.15], [0.45, -0.15, 0, -0.4], [0, -0.4, -0.45, -0.15], [-0.45, -0.15, -0.6, 0.3], [-0.6, 0.3, -0.45, 0.75], [-0.45, 0.75, 0, 1], [-0.5, -0.9, 0.5, -0.9]], [[-0.6, 0.2, 0, 0.9], [0, 0.9, 0.6, 0.2], [-0.6, -0.7, 0, 0], [0, 0, 0.6, -0.7]], [[-0.55, 1, -0.55, -0.2], [-0.55, -0.2, 0, -0.75], [0, -0.75, 0.55, -0.2], [0.55, -0.2, 0.55, 1], [0, 0.8, 0, 0]]]


## Runa solta, feita só de luz.
static func runa(f: Forma, qual: int, pos: Vector3, t: float, cor: Color, z: float = 0.0) -> void:
	for l: Array in TRACOS[qual % TRACOS.size()]:
		f.osso(pos + Vector3(l[0] * t, l[1] * t, z), pos + Vector3(l[2] * t, l[3] * t, z), t * 0.13, t * 0.13, cor, Forma.NEON)


## Pedra rúnica que flutua em volta dele.
static func pedra_runica(pai: Node3D, qual: int, pos: Vector3, rot: Vector3, tam: float) -> Node3D:
	var n := Node3D.new()
	n.position = pos
	n.rotation_degrees = rot
	n.scale = Vector3.ONE * tam
	pai.add_child(n)
	var f := Forma.new()
	var c := Color(0.2, 0.23, 0.27)
	f.caixa(Vector3(0.15, 0.23, 0.06), Vector3.ZERO, c, Vector3.ZERO, 0.018)
	f.caixa(Vector3(0.11, 0.29, 0.05), Vector3.ZERO, c.lightened(0.08), Vector3.ZERO, 0.018)
	for z: float in [-0.034, 0.034]:
		runa(f, qual, Vector3.ZERO, 0.066, JADE.lerp(Color.WHITE, 0.25), z)
	f.no(n)
	halo(n, Vector3.ZERO, 0.55, JADE, 0.35)
	return n


static func _mago(b: Boneco) -> void:
	pass
