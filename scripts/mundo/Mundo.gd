class_name Mundo
extends Node3D
## Vila, campo, riacho e Círculo de Pedra. O relevo é uma fórmula (`altura`), então qualquer um sabe onde é o chão.

const PASSO: float = 1.5
const CAMINHO_VILA: Array[Vector2] = [Vector2(0, 56), Vector2(0, 34), Vector2(0, 15), Vector2(0, 5), Vector2(-2, -10), Vector2(-9, -24), Vector2(3, -40), Vector2(0, -56), Vector2(0, -70)]
const CASAS_VILA: Array = [[-14.0, 43.0, 118.0, 0], [14.5, 44.0, -122.0, 1], [-16.0, 27.0, 72.0, 2], [16.0, 27.5, -70.0, 3], [-6.5, 55.0, 165.0, 4], [8.5, 56.0, -168.0, 0]]
const TELHADOS: Array[Color] = [Color(0.72, 0.2, 0.2), Color(0.16, 0.42, 0.62), Color(0.88, 0.5, 0.14), Color(0.42, 0.24, 0.58), Color(0.18, 0.5, 0.36)]
const MADEIRA := Color(0.42, 0.26, 0.16)
const PEDRA := Color(0.56, 0.54, 0.62)

# medidas do lugar atual; `prepara` troca tudo antes de montar
static var regiao: int = 0 # 0 = Vila dos Tempos Atuais, 1 = Montanhas do Norte, 2 = Vale dos Dinossauros, 3 = Império do Sol Eterno, 4 = Ilhas do Futuro, 5 = Torre da Rainha, 6 = Mar Sombrio, 7 = Porto Sem Volta
var mar: ShaderMaterial # nuvens embaixo da torre
static var salvo: bool = false # a Rainha foi vencida: a Fenda sumiu do céu
static var CAMINHO: Array[Vector2] = CAMINHO_VILA
static var CASAS: Array = CASAS_VILA
static var PRACA := Vector2(0, 34)
static var CIRCULO := Vector2(0, -70)
static var RAIO_CIRCULO: float = 8.4
static var LIMITE := Rect2(-42, -82, 90, 141)
static var PERIGO_Y: float = -99.0 # abaixo disto é abismo ou lava
static var MARGEM: float = 0.0 # distância segura do abismo
static var _r1: FastNoiseLite
static var _r2: FastNoiseLite
var _portais: Dictionary = {} # destino -> anel
var sol_parado: Node3D # só no deserto
var obstaculos: Array[Vector3] = [] # x, z, raio
var fenda_ceu: Node3D
var _ponteiros: Array[Node3D] = []
var _fechando: bool = false
var _ceu: ShaderMaterial
var fenda_chao: Node3D
var corpo := StaticBody3D.new()
var ambiente := Environment.new()
var _sol: DirectionalLight3D
var _claro: Array = [] # luz normal do lugar
var _apaga: Tween


static func prepara(r: int) -> void:
	regiao = r
	CAMINHO = [CAMINHO_VILA, Neve.CAMINHO, Vale.CAMINHO, Deserto.CAMINHO, Futuro.CAMINHO, Torre.CAMINHO, Abissal.caminho(), Porto.caminho() if r == 7 else []][r]
	CAMINHO = Chegada.caminho() + CAMINHO
	CASAS = [CASAS_VILA, Neve.CASAS, Vale.CASAS, Deserto.CASAS, Futuro.CASAS, Torre.CASAS, [], []][r]
	PRACA = [Vector2(0, 34), Neve.PRACA, Vale.PRACA, Deserto.PRACA, Futuro.PRACA, Torre.PRACA, Abissal.PRACA, Porto.PRACA][r]
	CIRCULO = [Vector2(0, -70), Neve.ARENA, Vale.ARENA, Deserto.ARENA, Futuro.ARENA, Torre.ARENA, Abissal.ARENA, Porto.ARENA][r]
	RAIO_CIRCULO = [8.4, 15.0, 15.0, 15.0, 15.0, 18.0, 19.0, 15.0][r]
	LIMITE = [Rect2(-42, -82, 90, 141), Rect2(-44, -84, 88, 143), Rect2(-44, -84, 88, 143), Rect2(-44, -86, 88, 145), Rect2(-46, -90, 92, 154), Rect2(-46, -80, 92, 146), Rect2(-66, -398, 132, 450), Rect2(-40, -232, 80, 285)][r]
	PERIGO_Y = [-99.0, -5.0, -0.5, -99.0, -9.0, -9.0, -99.0, -99.0][r]
	MARGEM = [0.0, 9.6, 6.0, 0.0, 0.0, 0.0, 0.0, 0.0][r]


## Até onde o herói anda, já com a trilha de chegada.
static func limite() -> Rect2:
	return LIMITE.merge(Rect2(LIMITE.position.x, 60, LIMITE.size.x, Chegada.FIM - 60.0)) if Chegada.tem() else LIMITE


static func perigo(p: Vector3) -> float:
	return Chegada.PERIGO if p.z > 62.0 and Chegada.tem() and regiao != 4 else PERIGO_Y


## Discos de chão, nos lugares feitos só de ilhas (x, z, raio, altura).
static func ilhas() -> Array[Vector4]:
	return Futuro.ILHAS if regiao == 4 else Torre.ILHAS


static func altura(x: float, z: float) -> float:
	if regiao == 6:
		return Abissal.altura(x, z)
	if regiao == 7:
		return Porto.altura(x, z)
	if regiao == 5:
		return Torre.altura(x, z)
	if regiao == 4:
		return Futuro.altura(x, z)
	if _r1 == null:
		_r1 = FastNoiseLite.new()
		_r1.seed = 21
		_r1.frequency = 0.02
		_r2 = FastNoiseLite.new()
		_r2.seed = 5
		_r2.frequency = 0.055
	var a: float = _r1.get_noise_2d(x, z)
	var b: float = _r2.get_noise_2d(x, z)
	if regiao == 1:
		return Chegada.altura(x, z, Neve.altura(x, z, a, b), a, b)
	if regiao == 2:
		return Chegada.altura(x, z, Vale.altura(x, z, a, b), a, b)
	if regiao == 3:
		return Chegada.altura(x, z, Deserto.altura(x, z, a, b), a, b)
	var h: float = maxf(a * 5.5 + b * 1.4 + 0.9, 0.05)
	var plano: float = minf(smoothstep(23.0, 34.0, Vector2(x, z - 38).length()), smoothstep(8.0, 16.0, Vector2(x, z - 5).length()))
	h *= plano
	h = lerpf(3.2, h, smoothstep(9.0, 21.0, Vector2(x - CIRCULO.x, z - CIRCULO.y).length()))
	var fora: float = maxf(maxf(x - 47.0, z - 62.0), -84.0 - z)
	h += smoothstep(0.0, 26.0, fora) * (19.0 + a * 16.0 + b * 7.0)
	h = lerpf(h, -4.0, smoothstep(31.0, 47.0, -x))
	return lerpf(h, -1.9, 1.0 - smoothstep(1.7, 4.8, absf(z - riacho(x))))


static func riacho(x: float) -> float: # no Norte é o meio do abismo; no Vale, da lava
	if regiao == 1:
		return Neve.abismo(x)
	if regiao == 2:
		return Vale.lava(x)
	if regiao >= 3: # aqui não há rio
		return 999.0
	return 5.0 + sin(x * 0.07) * 3.5


static func perto_caminho(p: Vector2) -> float:
	var d: float = 999.0
	for i in CAMINHO.size() - 1:
		d = minf(d, p.distance_to(Geometry2D.get_closest_point_to_segment(p, CAMINHO[i], CAMINHO[i + 1])))
	return d


static func no_chao(x: float, z: float) -> Vector3:
	return Vector3(x, altura(x, z), z)


func _ready() -> void:
	corpo.collision_layer = 1
	corpo.collision_mask = 0
	add_child(corpo)
	_luz()
	if regiao == 4: # só ilhas: não há relevo
		_longe()
		Futuro.monta(self)
		Chegada.monta(self)
		return
	if regiao == 5:
		_longe()
		Torre.monta(self)
		return
	if regiao == 6:
		Abissal.monta(self)
		return
	if regiao == 7:
		Porto.monta(self)
		return
	_relevo()
	if regiao > 0:
		_circulo()
		_longe()
		Chegada.ligada = false
		if regiao == 1:
			Neve.monta(self)
		elif regiao == 2:
			Vale.monta(self)
		else:
			Deserto.monta(self)
		Chegada.ligada = true
		Chegada.monta(self)
		return
	_agua()
	_vila()
	_ponte()
	_circulo()
	_longe()
	_natureza()


## O tempo fechado de cada época. chuva: 1 = água, 2 = neve, 3 = areia no vento, 4 = sujeirinha do mar.
static func clima() -> Dictionary:
	var c: Dictionary = [
		{"alto": Color(0.1, 0.115, 0.16), "baixo": Color(0.42, 0.37, 0.35), "nuvens": 1.0, "fenda": 0.3, "aurora": 0.0, "ambiente": Color(0.62, 0.68, 0.8), "forca": 0.72, "nevoa": Color(0.3, 0.285, 0.295), "densa": 0.0115, "sol": Color(1.0, 0.78, 0.6), "brilho": 1.15, "rumo": Vector3(-30, 138, 0), "chuva": 0.0},
		{"alto": Color(0.13, 0.17, 0.23), "baixo": Color(0.47, 0.53, 0.6), "nuvens": 1.0, "fenda": 0.1, "aurora": 0.18, "ambiente": Color(0.55, 0.66, 0.86), "forca": 0.5, "nevoa": Color(0.4, 0.46, 0.53), "densa": 0.018, "sol": Color(0.76, 0.86, 1.0), "brilho": 0.72, "rumo": Vector3(-30, 140, 0), "chuva": 2.0},
		{"alto": Color(0.13, 0.17, 0.21), "baixo": Color(0.46, 0.48, 0.47), "nuvens": 1.0, "fenda": 0.05, "aurora": 0.0, "ambiente": Color(0.6, 0.7, 0.8), "forca": 0.8, "nevoa": Color(0.36, 0.405, 0.42), "densa": 0.017, "sol": Color(0.8, 0.88, 1.0), "brilho": 1.35, "rumo": Vector3(-34, 142, 0), "chuva": 1.0},
		{"alto": Color(0.13, 0.115, 0.115), "baixo": Color(0.52, 0.41, 0.3), "nuvens": 0.9, "fenda": 0.1, "aurora": 0.0, "ambiente": Color(0.66, 0.68, 0.78), "forca": 0.85, "nevoa": Color(0.37, 0.3, 0.235), "densa": 0.013, "sol": Color(1.0, 0.8, 0.62), "brilho": 1.2, "rumo": Vector3(-26, 145, 0), "chuva": 3.0},
		{"alto": Color(0.04, 0.055, 0.1), "baixo": Color(0.2, 0.25, 0.32), "nuvens": 1.0, "fenda": 0.3, "aurora": 0.0, "ambiente": Color(0.55, 0.66, 0.9), "forca": 0.7, "nevoa": Color(0.13, 0.17, 0.225), "densa": 0.0075, "sol": Color(0.72, 0.84, 1.0), "brilho": 1.2, "rumo": Vector3(-34, 140, 0), "chuva": 1.0},
		{"alto": Color(0.03, 0.022, 0.045), "baixo": Color(0.3, 0.075, 0.085), "nuvens": 1.0, "fenda": 0.6, "aurora": 0.0, "ambiente": Color(0.6, 0.6, 0.72), "forca": 0.9, "nevoa": Color(0.15, 0.05, 0.07), "densa": 0.009, "sol": Color(1.0, 0.82, 0.76), "brilho": 1.0, "rumo": Vector3(-34, -140, 0), "chuva": 0.0},
		{"alto": Color(0.05, 0.3, 0.33), "baixo": Color(0.03, 0.2, 0.26), "nuvens": 0.0, "fenda": 0.0, "aurora": 0.0, "ambiente": Color(0.46, 0.64, 0.76), "forca": 0.95, "nevoa": Color(0.03, 0.2, 0.26), "densa": 0.024, "sol": Color(0.66, 0.88, 1.0), "brilho": 1.15, "rumo": Vector3(-62, 150, 0), "chuva": 4.0},
		{"alto": Color(0.075, 0.1, 0.13), "baixo": Color(0.26, 0.32, 0.35), "nuvens": 1.0, "fenda": 0.0, "aurora": 0.0, "ambiente": Color(0.5, 0.62, 0.74), "forca": 1.35, "nevoa": Color(0.15, 0.195, 0.22), "densa": 0.0155, "sol": Color(0.66, 0.8, 0.95), "brilho": 1.15, "rumo": Vector3(-38, 150, 0), "chuva": 1.0},
	][regiao]
	if salvo and regiao < 6: # a Rainha caiu: o céu abre um pouco
		c["alto"] = (c["alto"] as Color).lerp(Color(0.2, 0.34, 0.55), 0.6)
		c["baixo"] = (c["baixo"] as Color).lerp(Color(0.85, 0.72, 0.58), 0.6)
		c["nevoa"] = (c["nevoa"] as Color).lerp(Color(0.6, 0.55, 0.5), 0.5)
		c["nuvens"] = 0.35
		c["densa"] = float(c["densa"]) * 0.5
		c["forca"] = float(c["forca"]) * 1.25
		c["chuva"] = 0.0
	return c


func _luz() -> void:
	var env: Environment = ambiente
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_white = 6.0
	env.glow_enabled = true
	env.glow_intensity = 0.55
	env.glow_bloom = 0.0
	env.glow_hdr_threshold = 1.0
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE
	var m := ShaderMaterial.new()
	m.shader = load("res://assets/shaders/ceu.gdshader") as Shader
	var cl: Dictionary = clima()
	for k: String in ["alto", "baixo", "nuvens", "fenda", "aurora"]:
		m.set_shader_parameter(k, cl[k])
	if salvo:
		m.set_shader_parameter("fenda", 0.0)
	_ceu = m
	var ceu := Sky.new()
	ceu.sky_material = m
	ceu.radiance_size = Sky.RADIANCE_SIZE_32
	env.background_mode = Environment.BG_SKY
	env.sky = ceu
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = cl["ambiente"]
	env.ambient_light_energy = cl["forca"]
	env.fog_enabled = true
	env.fog_light_color = cl["nevoa"]
	env.fog_density = cl["densa"]
	env.fog_sky_affect = 0.0
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sol := DirectionalLight3D.new()
	sol.rotation_degrees = cl["rumo"]
	sol.light_color = cl["sol"]
	sol.light_energy = cl["brilho"]
	if cl["chuva"] > 0.0:
		_chuva()
	sol.shadow_enabled = true
	sol.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sol.directional_shadow_max_distance = 42.0
	sol.shadow_blur = 1.4
	add_child(sol)
	_sol = sol
	_claro = [sol.light_energy, env.ambient_light_energy, env.background_energy_multiplier, env.fog_light_energy]


## Escurece o lugar durante um especial (1 = luz normal).
func penumbra(k: float, dur: float = 0.35) -> void:
	if _apaga != null:
		_apaga.kill()
	if dur <= 0.0 or not is_inside_tree():
		_poe_luz(k)
		return
	_apaga = create_tween()
	_apaga.tween_method(_poe_luz, _sol.light_energy / float(_claro[0]), k, dur)


func _poe_luz(k: float) -> void:
	_sol.light_energy = float(_claro[0]) * k
	ambiente.ambient_light_energy = float(_claro[1]) * lerpf(1.0, k, 0.75)
	ambiente.background_energy_multiplier = float(_claro[2]) * k
	ambiente.fog_light_energy = float(_claro[3]) * k


var _fogos: Array[Vector3] = []
var _luzes: Array[OmniLight3D] = []


## Só quatro luzes de verdade: elas acompanham as tochas mais perto da câmera e tremem como fogo.
func _tochas() -> void:
	var cam: Camera3D = get_viewport().get_camera_3d()
	if _fogos.is_empty() or cam == null:
		return
	if _luzes.is_empty():
		for i in 4:
			var l := OmniLight3D.new()
			l.light_color = Color(1.0, 0.52, 0.2) if regiao != 6 else Color(0.45, 0.95, 0.85)
			l.omni_range = 11.0
			l.omni_attenuation = 1.2
			add_child(l)
			_luzes.append(l)
	var o: Vector3 = cam.global_position - cam.global_basis.z * 6.0
	_fogos.sort_custom(func(a: Vector3, b: Vector3) -> bool: return a.distance_squared_to(o) < b.distance_squared_to(o))
	var tt: float = Time.get_ticks_msec() * 0.001
	for i in 4:
		_luzes[i].visible = i < _fogos.size()
		if i < _fogos.size():
			_luzes[i].global_position = _fogos[i]
			_luzes[i].light_energy = 3.4 + 0.5 * sin(tt * 11.0 + i * 2.0) + 0.3 * sin(tt * 23.0 + i)


func _chuva() -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = QuadMesh.new()
	var tipo: float = clima()["chuva"]
	mm.instance_count = 1500 if tipo == 1.0 else 900
	for i in mm.instance_count:
		mm.set_instance_transform(i, Transform3D.IDENTITY)
		mm.set_instance_custom_data(i, Color(randf(), randf(), randf(), randf()))
	var n := MultiMeshInstance3D.new()
	n.multimesh = mm
	var mat := ShaderMaterial.new()
	mat.shader = load("res://assets/shaders/chuva.gdshader") as Shader
	mat.set_shader_parameter("tipo", tipo)
	n.material_override = mat
	n.custom_aabb = AABB(Vector3(-500, -100, -500), Vector3(1000, 300, 1000))
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(n)


static func fogo(pai: Node3D, p: Vector3, s: float = 1.0) -> void:
	for k in 3:
		var q := MeshInstance3D.new()
		var qm := QuadMesh.new()
		qm.size = Vector2(0.75, 1.15) * s * [1.0, 0.72, 0.45][k]
		q.mesh = qm
		q.position = p + Vector3(0, 0.36 * s * [1.0, 0.8, 0.6][k], 0)
		var mt := StandardMaterial3D.new()
		mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mt.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		mt.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
		mt.albedo_texture = load("res://assets/feras/fogo.png") as Texture2D
		mt.albedo_color = [Color(1.0, 0.28, 0.05), Color(1.3, 0.62, 0.15), Color(1.6, 1.2, 0.6)][k]
		q.material_override = mt
		q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		pai.add_child(q)
	if pai is Mundo:
		(pai as Mundo)._fogos.append(p + Vector3(0, 0.7, 0))


static func velha(viva: bool, qual: String = "") -> Mesh:
	var c: Node = (load("res://assets/feras/arvore_%s.glb" % (qual if qual != "" else "viva" if viva else "seca")) as PackedScene).instantiate()
	var ms: Mesh = (c.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh
	c.free()
	var casca := StandardMaterial3D.new()
	casca.albedo_texture = load("res://assets/texturas/pedra.jpg") as Texture2D
	casca.albedo_color = Color(0.36, 0.29, 0.24)
	casca.uv1_scale = Vector3(1.0, 0.7, 1)
	casca.roughness = 0.75
	ms.surface_set_material(0, casca)
	if viva:
		var f: ShaderMaterial = _folha("galho", 0.03, 2.1)
		f.set_shader_parameter("clima", {"pinheiro": Vector3(0.085, 0.13, 0.12), "palmeira": Vector3(0.27, 0.23, 0.13)}.get(qual, Vector3(0.2, 0.25, 0.14) if regiao != 4 else Vector3(0.13, 0.16, 0.2)))
		if qual == "pinheiro":
			f.set_shader_parameter("neve", 0.85)
		ms.surface_set_material(1, f)
	return ms


func _relevo() -> void:
	_placa(-90.0, -126.0, 120, 150 if not Chegada.tem() else 186)
	if Chegada.tem(): # a travessia comprida, em pedaços
		for b in 2:
			_placa(-60.0, 151.5 + b * 97.5, 81, 66)


func _placa(x0: float, z0: float, nx: int, nz: int) -> void:
	var longe: bool = z0 > 150.0
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var c := PackedColorArray()
	var ix := PackedInt32Array()
	var h := PackedFloat32Array()
	h.resize(nx * nz)
	for k in nz:
		for i in nx:
			h[k * nx + i] = altura(x0 + i * PASSO, z0 + k * PASSO)
	for k in nz:
		for i in nx:
			var p := Vector3(x0 + i * PASSO, h[k * nx + i], z0 + k * PASSO)
			var hx: float = h[k * nx + mini(i + 1, nx - 1)] - h[k * nx + maxi(i - 1, 0)]
			var hz: float = h[mini(k + 1, nz - 1) * nx + i] - h[maxi(k - 1, 0) * nx + i]
			var nn := Vector3(-hx, PASSO * 2.0, -hz).normalized()
			v.append(p)
			n.append(nn)
			var q := Vector2(p.x, p.z)
			var trilha: float = 0.0
			if not Chegada.no_fosso(p.z, 5.5) and (longe or absf(p.x) < 16.0):
				trilha = 1.0 - smoothstep(1.2, 3.2, perto_caminho(q) if not longe else absf(p.x - Chegada.eixo(p.z)))
			var praca: float = 1.0 - smoothstep(7.0, 9.5, q.distance_to(PRACA))
			praca = maxf(praca, 1.0 - smoothstep(RAIO_CIRCULO - 0.9, RAIO_CIRCULO + 1.6, q.distance_to(CIRCULO)))
			var areia: float = 1.0 - smoothstep(-0.7, -0.05, p.y)
			var rocha: float = smoothstep(0.86, 0.68, nn.y) * (smoothstep(1.5, 4.0, p.y) if regiao == 0 else 1.0)
			if regiao == 7: # pedra molhada no meio, lama e areia dos lados
				praca = 1.0 - smoothstep(3.0, 4.2, absf(p.x - Porto.eixo(p.z)) + 0.8 * sin(p.z * 0.7) * sin(p.x * 1.3)) if p.z > -103.0 else 1.0
				areia = 1.0 - smoothstep(0.2, 1.0, p.y)
				trilha = 1.0
			c.append(Color(trilha, areia, rocha, praca))
	for k in nz - 1:
		for i in nx - 1:
			var q: int = k * nx + i
			ix.append_array(PackedInt32Array([q, q + 1, q + nx, q + 1, q + nx + 1, q + nx]))
	var a: Array = []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = v
	a[Mesh.ARRAY_NORMAL] = n
	a[Mesh.ARRAY_COLOR] = c
	a[Mesh.ARRAY_INDEX] = ix
	var malha := ArrayMesh.new()
	malha.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	var m := ShaderMaterial.new()
	m.shader = load("res://assets/shaders/chao.gdshader") as Shader
	for t: Array in [["grama", "grama"], ["terra", "terra"], ["areia", "areia"], ["rocha", "pedra"], ["calcada", "paralelepipedo"]]:
		m.set_shader_parameter(t[0], load("res://assets/texturas/%s.jpg" % t[1]))
	if regiao == 1:
		m.set_shader_parameter("grama", load("res://assets/texturas/neve.jpg"))
		m.set_shader_parameter("areia", load("res://assets/texturas/pedra.jpg"))
		m.set_shader_parameter("tom1", Vector3(0.6, 0.68, 0.82))
		m.set_shader_parameter("tom2", Vector3(0.78, 0.82, 0.9))
	elif regiao == 2:
		m.set_shader_parameter("areia", load("res://assets/texturas/pedra.jpg"))
		m.set_shader_parameter("tom1", Vector3(0.75, 0.85, 0.55))
		m.set_shader_parameter("tom2", Vector3(1.05, 1.0, 0.66))
	elif regiao == 3:
		m.set_shader_parameter("grama", load("res://assets/texturas/areia.jpg"))
		m.set_shader_parameter("tom1", Vector3(0.52, 0.44, 0.36))
		m.set_shader_parameter("tom2", Vector3(0.66, 0.56, 0.45))
		m.set_shader_parameter("tom_rocha", Vector3(0.75, 0.62, 0.52))
	elif regiao == 7:
		m.set_shader_parameter("tom_rocha", Vector3(0.6, 0.66, 0.7))
		m.set_shader_parameter("tom_calcada", Vector3(0.72, 0.8, 0.86))
	malha.surface_set_material(0, m)
	var mi := MeshInstance3D.new()
	mi.mesh = malha
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	var fs := PackedVector3Array()
	fs.resize(ix.size())
	for k in ix.size():
		fs[k] = v[ix[k]]
	var forma := ConcavePolygonShape3D.new()
	forma.set_faces(fs)
	_colisor(forma, Transform3D.IDENTITY)


func _colisor(forma: Shape3D, xf: Transform3D) -> void:
	var cs := CollisionShape3D.new()
	cs.shape = forma
	cs.transform = xf
	corpo.add_child(cs)


func _cilindro(x: float, z: float, r: float, alto: float = 4.0) -> void:
	var s := CylinderShape3D.new()
	s.radius = r
	s.height = alto
	_colisor(s, Transform3D(Basis.IDENTITY, Vector3(x, altura(x, z) + alto * 0.5 - 0.3, z)))
	obstaculos.append(Vector3(x, z, r))


## A Fenda do céu se fecha e o dia volta, aos poucos.
func fecha_ceu(dur: float) -> void:
	var pinta: Callable = func(k: float) -> void: # tempestade vira mar de nuvens claras
		_ceu.set_shader_parameter("nuvens", lerpf(0.7, 0.12, k))
		if mar != null:
			mar.set_shader_parameter("clara", Color(0.72, 0.3, 0.72).lerp(Color(1.0, 0.8, 0.8), k))
			mar.set_shader_parameter("escura", Color(0.12, 0.07, 0.3).lerp(Color(0.5, 0.5, 0.85), k))
			mar.set_shader_parameter("longe", Color(0.92, 0.36, 0.5).lerp(Color(1.0, 0.8, 0.62), k))
	create_tween().tween_method(pinta, 0.0, 1.0, dur)
	_fechando = true
	var t: Tween = create_tween().set_parallel()
	t.tween_property(fenda_ceu, "scale", Vector3(0.0, 1.25, 1.0), dur * 0.6).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_BACK)
	t.tween_property(_ceu, "shader_parameter/alto", Color(0.08, 0.4, 0.98), dur)
	t.tween_property(_ceu, "shader_parameter/baixo", Color(1.0, 0.84, 0.62), dur)
	t.tween_method(func(v: float) -> void: _ceu.set_shader_parameter("fenda", v), 1.0, 0.0, dur)
	t.tween_property(ambiente, "fog_light_color", Color(0.95, 0.8, 0.76), dur)


func _agua() -> void:
	var p := PlaneMesh.new()
	p.size = Vector2(420, 420)
	var m := ShaderMaterial.new()
	m.shader = load("res://assets/shaders/agua.gdshader") as Shader
	p.material = m
	var mi := MeshInstance3D.new()
	mi.mesh = p
	mi.position = Vector3(-60, -1.05, -20)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


# ------------------------------------------------------------------ construções

func _forma() -> Forma:
	var f := Forma.new()
	f.padrao = Forma.CENA
	return f


func _vila() -> void:
	for c: Array in CASAS:
		_casa(c[0], c[1], c[2], c[3])
	_torre_relogio()
	_banca(8.6, 32.0)
	var f := _forma()
	# cerca e portão da vila
	for sx: float in [-1.0, 1.0]:
		for i in 9:
			var x: float = sx * (2.6 + i * 2.1)
			var y: float = altura(x, 14.5)
			f.caixa(Vector3(0.2, 1.25, 0.2), Vector3(x, y + 0.5, 14.5), MADEIRA, Vector3(0, i * 9, 0), 0.04)
			if i < 8:
				for hh: float in [0.45, 0.9]:
					f.caixa(Vector3(2.15, 0.13, 0.08), Vector3(x + sx * 1.05, y + hh, 14.5), MADEIRA.lightened(0.12), Vector3(0, 0, sin(i * 3.0) * 3.0), 0.03)
		f.caixa(Vector3(0.42, 3.5, 0.42), Vector3(sx * 2.1, 1.6, 14.5), MADEIRA.darkened(0.15), Vector3.ZERO, 0.07)
		_cilindro(sx * 2.1, 14.5, 0.32)
		var cerca := BoxShape3D.new()
		cerca.size = Vector3(17.5, 3.0, 0.4)
		_colisor(cerca, Transform3D(Basis.IDENTITY, Vector3(sx * 11.2, 1.0, 14.5)))
	f.caixa(Vector3(5.6, 0.4, 0.5), Vector3(0, 3.35, 14.5), MADEIRA.darkened(0.1), Vector3.ZERO, 0.1)
	f.caixa(Vector3(2.6, 0.85, 0.16), Vector3(0, 2.72, 14.5), Color(0.86, 0.7, 0.45), Vector3.ZERO, 0.05)
	# canteiros, barris e caixotes
	for b: Array in [[-9.5, 30.0], [-10.2, 30.6], [10.8, 36.5], [-8.2, 47.0], [18.5, 34.0]]:
		f.cil(0.42, 0.42, 0.95, Vector3(b[0], 0.47, b[1]), Color(0.5, 0.3, 0.17))
		for hh: float in [0.2, 0.75]:
			f.cil(0.45, 0.45, 0.07, Vector3(b[0], hh, b[1]), Color(0.3, 0.3, 0.36))
		_cilindro(b[0], b[1], 0.45, 1.3)
	for b: Array in [[10.9, 34.6, 10.0], [-18.0, 34.0, 30.0], [6.0, 50.0, -20.0]]:
		f.caixa(Vector3(0.95, 0.85, 0.95), Vector3(b[0], 0.42, b[1]), Color(0.66, 0.46, 0.27), Vector3(0, b[2], 0), 0.05)
		_cilindro(b[0], b[1], 0.6, 1.2)
	f.no(self)
	_texto("VILA DOS TEMPOS ATUAIS", Vector3(0, 2.74, 14.6), 0.0)
	_texto("VILA DOS TEMPOS ATUAIS", Vector3(0, 2.74, 14.4), 180.0)
	# postes de luz
	for p: Vector2 in [Vector2(-6.4, 28), Vector2(6.4, 28), Vector2(-6.4, 40.5), Vector2(6.4, 40.5), Vector2(-3.2, 17.5), Vector2(3.2, 17.5)]:
		_poste(p.x, p.y)


func _texto(t: String, pos: Vector3, giro: float) -> void:
	var l := Label3D.new()
	l.text = t
	l.font_size = 64
	l.pixel_size = 0.0042 * minf(1.0, 16.0 / t.length()) # cabe na tábua
	l.modulate = Color(0.86, 0.72, 0.46)
	l.outline_size = 0
	l.position = pos
	l.rotation_degrees.y = giro
	l.shaded = false
	add_child(l)


func _poste(x: float, z: float) -> void:
	var y: float = altura(x, z)
	var f := _forma()
	f.cil(0.16, 0.13, 0.3, Vector3(0, 0.15, 0), Color(0.24, 0.24, 0.32))
	f.cil(0.06, 0.05, 2.7, Vector3(0, 1.5, 0), Color(0.2, 0.2, 0.28))
	f.cil(0.05, 0.27, 0.16, Vector3(0, 3.36, 0), Color(0.2, 0.2, 0.28), Vector3(180, 0, 0), Forma.FOSCO, 6)
	f.cil(0.12, 0.19, 0.38, Vector3(0, 3.06, 0), Color(1.0, 0.72, 0.32), Vector3.ZERO, Forma.BRILHO, 6)
	var n: MeshInstance3D = f.no(self)
	n.position = Vector3(x, y, z)
	_cilindro(x, z, 0.18)


func _casa(x: float, z: float, giro: float, modelo: int) -> void:
	var n := Node3D.new()
	n.position = Vector3(x, 0, z)
	n.rotation_degrees.y = giro
	add_child(n)
	var f := _forma()
	var telha: Color = TELHADOS[modelo]
	var parede: Color = [Color(0.93, 0.85, 0.7), Color(0.9, 0.78, 0.66), Color(0.82, 0.86, 0.84), Color(0.95, 0.88, 0.76), Color(0.9, 0.82, 0.88)][modelo]
	var viga := Color(0.33, 0.2, 0.13)
	f.caixa(Vector3(5.3, 0.9, 4.8), Vector3(0, 0.25, 0), PEDRA, Vector3.ZERO, 0.12)
	f.caixa(Vector3(4.9, 3.0, 4.4), Vector3(0, 2.0, 0), parede, Vector3.ZERO, 0.1)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			f.caixa(Vector3(0.32, 3.1, 0.32), Vector3(sx * 2.38, 2.0, sz * 2.13), viga, Vector3.ZERO, 0.06)
		f.caixa(Vector3(0.18, 0.24, 4.5), Vector3(sx * 2.46, 2.1, 0), viga, Vector3.ZERO, 0.05)
	for sz: float in [-1.0, 1.0]:
		f.caixa(Vector3(5.0, 0.28, 0.26), Vector3(0, 3.5, sz * 2.17), viga, Vector3.ZERO, 0.05)
		f.prisma(Vector3(4.9, 2.6, 0.3), Vector3(0, 4.75, sz * 2.02), parede)
		f.caixa(Vector3(0.24, 2.3, 0.14), Vector3(0, 4.6, sz * 2.2), viga, Vector3.ZERO, 0.04)
	# telhado de telhas em fiadas, com a beirada para fora
	for sx: float in [-1.0, 1.0]:
		for k in 7:
			var t: float = k / 6.0
			for q in 7:
				var cor: Color = telha.darkened(0.12 * ((k + q) % 2)).lightened(0.06 * ((k * 3 + q) % 3))
				f.caixa(Vector3(0.72, 0.13, 0.78), Vector3(sx * lerpf(3.05, 0.22, t), lerpf(3.28, 6.12, t), -2.28 + q * 0.76), cor, Vector3(0, 0, -sx * 40), 0.0)
	f.caixa(Vector3(0.42, 0.3, 5.5), Vector3(0, 6.32, 0), telha.darkened(0.35), Vector3.ZERO, 0.1)
	# porta, degrau e janelas acesas (frente = -Z)
	f.caixa(Vector3(1.35, 2.2, 0.2), Vector3(-0.9, 1.65, -2.2), viga, Vector3.ZERO, 0.08)
	f.caixa(Vector3(1.05, 1.95, 0.26), Vector3(-0.9, 1.6, -2.2), telha.lerp(viga, 0.45), Vector3.ZERO, 0.08)
	f.bola(0.075, Vector3(-0.52, 1.55, -2.36), Boneco.LATAO, Vector3.ONE, Vector3.ZERO, Forma.METAL)
	f.caixa(Vector3(1.7, 0.36, 0.9), Vector3(-0.9, 0.3, -2.75), PEDRA.lightened(0.1), Vector3.ZERO, 0.08)
	for j: Array in [[Vector3(1.25, 2.2, -2.2), 0.0], [Vector3(2.45, 2.3, 0.2), 90.0], [Vector3(-2.45, 2.3, 0.2), 90.0], [Vector3(0, 4.7, -2.18), 0.0]]:
		f.caixa(Vector3(1.25, 1.2, 0.2), j[0], viga, Vector3(0, j[1], 0), 0.05)
		f.caixa(Vector3(0.95, 0.9, 0.26), j[0], Color(0.95, 0.6, 0.25), Vector3(0, j[1], 0), 0.03, Forma.BRILHO)
		f.caixa(Vector3(0.08, 0.95, 0.3), j[0], viga, Vector3(0, j[1], 0), 0.02)
		f.caixa(Vector3(0.98, 0.08, 0.3), j[0], viga, Vector3(0, j[1], 0), 0.02)
	# floreira
	f.caixa(Vector3(1.35, 0.28, 0.4), Vector3(1.25, 1.5, -2.42), MADEIRA, Vector3.ZERO, 0.05)
	for i in 7:
		f.bola(0.13, Vector3(0.7 + i * 0.18, 1.72 + 0.05 * (i % 2), -2.44), [Color(0.95, 0.3, 0.45), Color(1.0, 0.8, 0.25), Color(0.35, 0.65, 0.28)][i % 3], Vector3.ONE, Vector3.ZERO, Forma.FOSCO)
	# chaminé
	f.caixa(Vector3(0.75, 2.4, 0.75), Vector3(1.4, 5.7, 1.0), PEDRA.darkened(0.1), Vector3.ZERO, 0.08)
	f.caixa(Vector3(0.95, 0.25, 0.95), Vector3(1.4, 6.9, 1.0), PEDRA.darkened(0.25), Vector3.ZERO, 0.06)
	f.no(n)
	var b := BoxShape3D.new()
	b.size = Vector3(5.3, 7.0, 4.8)
	_colisor(b, Transform3D(Basis(Vector3.UP, deg_to_rad(giro)), Vector3(x, 3.0, z)))
	obstaculos.append(Vector3(x, z, 3.4))


## Torre do relógio parado, no centro da praça: o símbolo da vila.
func _torre_relogio() -> void:
	var f := _forma()
	f.cil(2.5, 2.35, 0.45, Vector3(0, 0.15, 0), PEDRA, Vector3.ZERO, Forma.FOSCO, 8)
	f.cil(1.9, 1.75, 0.4, Vector3(0, 0.52, 0), PEDRA.lightened(0.12), Vector3.ZERO, Forma.FOSCO, 8)
	f.caixa(Vector3(1.6, 5.2, 1.6), Vector3(0, 3.2, 0), Color(0.78, 0.72, 0.68), Vector3.ZERO, 0.12)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			f.caixa(Vector3(0.34, 5.4, 0.34), Vector3(sx * 0.75, 3.25, sz * 0.75), PEDRA.darkened(0.12), Vector3.ZERO, 0.06)
	f.caixa(Vector3(2.25, 0.35, 2.25), Vector3(0, 5.85, 0), PEDRA, Vector3.ZERO, 0.1)
	f.caixa(Vector3(1.95, 1.95, 1.95), Vector3(0, 6.95, 0), Color(0.3, 0.24, 0.42), Vector3.ZERO, 0.14)
	f.cil(1.75, 0.05, 2.1, Vector3(0, 8.95, 0), Color(0.16, 0.42, 0.62), Vector3(0, 45, 0), Forma.FOSCO, 4)
	f.bola(0.2, Vector3(0, 10.05, 0), Boneco.LATAO, Vector3.ONE, Vector3.ZERO, Forma.METAL)
	for i in 4:
		var b := Basis(Vector3.UP, PI * 0.5 * i)
		var g: float = 90.0 * i
		f.cil(0.78, 0.78, 0.12, b * Vector3(0, 6.95, -0.98), Boneco.LATAO, Vector3(90, g, 0), Forma.METAL, 24)
		f.cil(0.66, 0.66, 0.14, b * Vector3(0, 6.95, -0.99), Color(0.85, 0.78, 0.62), Vector3(90, g, 0), Forma.BRILHO, 24)
		if salvo: # os ponteiros voltaram a andar
			for k in 2:
				var eixo := Node3D.new()
				eixo.position = Vector3(PRACA.x, 6.95, PRACA.y) + b * Vector3(0, 0, -1.08)
				eixo.rotation.y = PI * 0.5 * i
				add_child(eixo)
				var pf := Forma.new()
				pf.caixa(Vector3(0.09 + k * 0.02, 0.5 - k * 0.14, 0.05), Vector3(0, 0.22 - k * 0.07, 0), Color(0.12, 0.08, 0.16), Vector3.ZERO, 0.01)
				pf.no(eixo, false)
				eixo.set_meta("rapidez", [0.5, 0.042][k])
				_ponteiros.append(eixo)
			continue
		f.caixa(Vector3(0.09, 0.5, 0.05), b * Vector3(0.0, 7.17, -1.08), Color(0.12, 0.08, 0.16), Vector3(0, g, 0), 0.01)
		f.caixa(Vector3(0.08, 0.38, 0.05), b * Vector3(0.13, 6.85, -1.08), Color(0.12, 0.08, 0.16), Vector3(0, g, 52), 0.01)
	# rachadura do tempo subindo pela torre
	var r: Array[Vector3] = [Vector3(-0.5, 0.8, -0.84), Vector3(-0.1, 1.7, -0.84), Vector3(-0.4, 2.5, -0.84), Vector3(0.2, 3.6, -0.84), Vector3(-0.05, 4.4, -0.84), Vector3(0.4, 5.6, -0.84)]
	for i in (5 if not salvo else 0):
		f.osso(r[i], r[i + 1], 0.045, 0.045, Boneco.VIOLETA, Forma.BRILHO)
		f.osso(r[i] * Vector3(-1, 1, -1), r[i + 1] * Vector3(-1, 1, -1), 0.045, 0.045, Boneco.VIOLETA, Forma.BRILHO)
	f.no(self).position = Vector3(PRACA.x, 0, PRACA.y)
	_cilindro(PRACA.x, PRACA.y, 2.3, 9.0)


func _banca(x: float, z: float) -> void:
	var f := _forma()
	f.caixa(Vector3(3.0, 0.95, 1.1), Vector3(0, 0.47, 0), MADEIRA.lightened(0.1), Vector3.ZERO, 0.06)
	for sx: float in [-1.4, 1.4]:
		for sz: float in [-0.5, 0.9]:
			f.cil(0.06, 0.06, 2.6, Vector3(sx, 1.3, sz), MADEIRA)
	for i in 8:
		f.caixa(Vector3(0.42, 0.08, 2.1), Vector3(-1.47 + i * 0.42, 2.62, 0.15), Color(0.92, 0.88, 0.8) if i % 2 == 0 else Color(0.1, 0.5, 0.6), Vector3(14, 0, 0), 0.03)
	for i in 5: # peixes e frutas
		f.bola(0.16, Vector3(-1.1 + i * 0.32, 1.05, -0.15 + 0.12 * (i % 2)), [Color(0.95, 0.35, 0.2), Color(1.0, 0.7, 0.15)][i % 2])
		f.bola(0.14, Vector3(0.75 + (i % 3) * 0.22, 1.02, -0.25 + (i / 3) * 0.35), Color(0.5, 0.7, 0.85), Vector3(0.6, 0.5, 1.7))
	var n: MeshInstance3D = f.no(self)
	n.position = Vector3(x, 0, z)
	n.rotation_degrees.y = 72
	_cilindro(x, z, 1.5, 3.0)


func _ponte() -> void:
	var f := _forma()
	for i in 17:
		var t: float = i / 16.0
		var y: float = 0.12 + 0.62 * sin(t * PI)
		f.caixa(Vector3(3.0, 0.16, 0.6), Vector3(0, y, 0.2 + t * 9.6), MADEIRA.lightened(0.1 + 0.07 * (i % 3)), Vector3(-cos(t * PI) * 11.0, 0, 0), 0.04)
		if i % 4 == 0:
			for sx: float in [-1.4, 1.4]:
				f.caixa(Vector3(0.2, 1.5, 0.2), Vector3(sx, y + 0.45, 0.2 + t * 9.6), MADEIRA.darkened(0.2), Vector3.ZERO, 0.05)
	for i in 4:
		var a: float = i / 4.0
		var b: float = (i + 1) / 4.0
		for sx: float in [-1.4, 1.4]:
			f.osso(Vector3(sx, 1.15 + 0.62 * sin(a * PI), 0.2 + a * 9.6), Vector3(sx, 1.15 + 0.62 * sin(b * PI), 0.2 + b * 9.6), 0.07, 0.07, MADEIRA)
		var piso := BoxShape3D.new()
		var pa := Vector3(0, 0.12 + 0.62 * sin(a * PI), 0.2 + a * 9.6)
		var pb := Vector3(0, 0.12 + 0.62 * sin(b * PI), 0.2 + b * 9.6)
		piso.size = Vector3(3.0, 0.3, pa.distance_to(pb) + 0.12)
		_colisor(piso, Transform3D(Basis.looking_at(pb - pa), (pa + pb) * 0.5 + Vector3(0, -0.06, 0)))
	f.no(self)
	for sx: float in [-1.4, 1.4]:
		var lado := BoxShape3D.new()
		lado.size = Vector3(0.16, 2.6, 9.6)
		_colisor(lado, Transform3D(Basis.IDENTITY, Vector3(sx, 1.0, 5.0)))


func _circulo() -> void:
	var y: float = altura(CIRCULO.x, CIRCULO.y)
	var f := _forma()
	var quantas: int = 9 if regiao == 0 else 15
	for i in quantas:
		var a: float = TAU * i / quantas + 0.35
		var p := Vector2(cos(a), sin(a)) * RAIO_CIRCULO + CIRCULO
		if absf(p.x) < (2.6 if regiao == 0 else 5.0) and p.y > CIRCULO.y: # deixa a entrada livre
			continue
		var alto: float = 2.6 + 1.3 * absf(sin(i * 2.4))
		f.pedra(i % 3, Vector3(0.75, alto * 0.62, 0.55), Vector3(p.x, y + alto * 0.42, p.y), (PEDRA if regiao < 3 else Color(0.82, 0.6, 0.42)).darkened(0.05 * (i % 3)), Vector3(sin(i * 5.0) * 6.0, -rad_to_deg(a), 0))
		f.osso(Vector3(p.x, y + 0.7, p.y).lerp(Vector3(CIRCULO.x, y + 0.7, CIRCULO.y), 0.085), Vector3(p.x, y + 1.7, p.y).lerp(Vector3(CIRCULO.x, y + 1.7, CIRCULO.y), 0.08), 0.045, 0.03, Color(0.25, 0.85, 1.0), Forma.BRILHO)
		_cilindro(p.x, p.y, 0.85)
	f.no(self)
	fenda_chao = _fenda(Vector3(CIRCULO.x, y + 2.3, CIRCULO.y - (3.4 if regiao == 0 else 11.0)), 4.6, 0.3, 4)


## Portal entre as épocas: um anel de luz que gira.
func abre_portal(pos: Vector3, ir: String, nome: String) -> void:
	var portal := Node3D.new()
	_portais[ir] = portal
	portal.position = pos + Vector3(0, 1.9, 0)
	add_child(portal)
	for k: Array in [[1.35, 1.75, Color(0.3, 0.85, 1.0), 1.5, 0.99], [0.95, 1.3, Boneco.VIOLETA, 1.1, 0.6], [0.4, 0.85, Color(0.5, 0.9, 1.0), 0.9, 0.35]]:
		var t := TorusMesh.new()
		t.inner_radius = k[0]
		t.outer_radius = k[1]
		t.rings = 9 # poucas pontas de propósito: dá para ver girando
		t.ring_segments = 5
		var mi := MeshInstance3D.new()
		mi.mesh = t
		mi.rotation_degrees.x = 90
		mi.scale.y = 0.25
		mi.material_override = luz(k[2], k[3], k[4])
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		portal.add_child(mi)
	var l := Label3D.new()
	l.text = nome
	l.font = HUD.fonte()
	l.font_size = 72
	l.pixel_size = 0.005
	l.outline_size = 20
	l.outline_modulate = HUD.TINTA
	l.position.y = 2.25
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	portal.add_child(l)


func portal(ir: String) -> Node3D:
	return _portais.get(ir)


## Portal que o herói está atravessando ("" se nenhum).
func portal_em(p: Vector3) -> String:
	for ir: String in _portais:
		var d: Vector3 = p - (_portais[ir] as Node3D).position
		if Vector2(d.x, d.z).length() < 1.1 and absf(d.y) < 2.4:
			return ir
	return ""


func _fenda(pos: Vector3, h: float, larg: float, semente: int) -> Node3D:
	var n := Node3D.new()
	n.position = pos
	add_child(n)
	var r := RandomNumberGenerator.new()
	r.seed = semente
	var c: Array[Vector3] = []
	var w: Array[float] = []
	for i in 13:
		var t: float = i / 12.0
		c.append(Vector3((r.randf() - 0.5) * h * 0.13 * (1.0 if i % 2 == 0 else -1.0) + (t - 0.5) * h * 0.14, (t - 0.5) * h, 0))
		w.append(larg * pow(sin(t * PI), 0.7) * r.randf_range(0.65, 1.2) + 0.002)
	for camada: Array in [[4.2, Boneco.VIOLETA, 0.5, 0.13, -0.3], [2.3, Boneco.VIOLETA, 0.8, 0.3, -0.2], [1.35, Boneco.VIOLETA, 1.6, 1.0, -0.1], [1.0, Color(0.9, 0.85, 1), 1.7, 1.0, 0.0]]:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in 12:
			var x := Vector3(w[i] * float(camada[0]), 0, 0)
			var y := Vector3(w[i + 1] * float(camada[0]), 0, 0)
			for v: Vector3 in [c[i] - x, c[i + 1] - y, c[i + 1] + y, c[i] - x, c[i + 1] + y, c[i] + x]:
				st.add_vertex(v)
		var mi := MeshInstance3D.new()
		mi.mesh = st.commit()
		mi.material_override = luz(camada[1], camada[2], camada[3])
		mi.position.z = float(camada[4]) * h * 0.02
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.add_child(mi)
	return n


static func luz(cor: Color, forca: float, alfa: float = 1.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(cor.r * forca, cor.g * forca, cor.b * forca, alfa)
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.disable_fog = true
	if alfa < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	return m


## Ao fundo: a Fenda no céu, a torre da Rainha e ilhas flutuantes (os próximos lugares).
func _longe() -> void:
	fenda_ceu = _fenda(Vector3(-52, 78, -215) if regiao != 5 else Vector3(0, 74, -190), 112.0, 3.4 if regiao != 5 else 6.0, 9)
	fenda_ceu.visible = not salvo
	var f := _forma()
	var roxo := Color(0.2, 0.15, 0.33)
	if regiao != 5 and not salvo: # a torre da Rainha no horizonte
		f.cil(11.0, 6.0, 50.0, Vector3(-52, 20, -205), roxo, Vector3.ZERO, Forma.FOSCO, 8)
		f.cil(8.5, 7.0, 6.0, Vector3(-52, 47, -205), roxo.lightened(0.06), Vector3.ZERO, Forma.FOSCO, 8)
		for i in 5:
			var a: float = TAU * i / 5.0
			f.cil(2.0, 0.1, 17.0, Vector3(-52 + cos(a) * 6.5, 56, -205 + sin(a) * 6.5), roxo, Vector3.ZERO, Forma.FOSCO, 6)
		for i in 6:
			f.caixa(Vector3(1.0, 3.0, 0.5), Vector3(-56 + i * 1.7, 22 + (i * 7) % 20, -196.5), Boneco.VIOLETA, Vector3.ZERO, 0.0, Forma.BRILHO)
	for p: Array in [] if regiao != 4 else [[-84.0, 40.0, -128.0, 9.0], [58.0, 52.0, -135.0, 11.0], [-88.0, 60.0, -90.0, 7.0], [84.0, 34.0, -70.0, 6.0]]:
		var c := Vector3(p[0], p[1], p[2])
		var r: float = p[3]
		f.cil(r * 0.12, r, r * 1.5, c - Vector3(0, r * 0.75, 0), Color(0.3, 0.3, 0.32), Vector3.ZERO, Forma.FOSCO, 9)
		f.cil(r, r * 0.92, r * 0.18, c + Vector3(0, r * 0.08, 0), Color(0.42, 0.68, 0.22), Vector3.ZERO, Forma.FOSCO, 9)
		for k in 5:
			var q: Vector3 = c + Vector3(cos(k * 2.4) * r * 0.55, r * 0.15, sin(k * 2.4) * r * 0.55)
			f.cil(0.2, 0.15, r * 0.4, q + Vector3(0, r * 0.2, 0), MADEIRA)
			f.bola(r * 0.2, q + Vector3(0, r * 0.45, 0), [Color(0.9, 0.45, 0.6), Color(0.35, 0.65, 0.25)][k % 2])
	f.no(self, false)


# ------------------------------------------------------------------ natureza

func _natureza() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	var troncos: Array[Transform3D] = []
	var copas: Array[Transform3D] = []
	var dentro: int = 0
	var tenta: int = 0
	var longe: Array[Transform3D] = []
	while troncos.size() + copas.size() + longe.size() < 150 and tenta < 3000:
		tenta += 1
		var p := Vector2(rng.randf_range(-40, 72), rng.randf_range(-108, 84))
		var jogavel: bool = LIMITE.grow(3.0).has_point(p)
		if jogavel and dentro >= 62:
			continue
		if perto_caminho(p) < 4.6 or p.distance_to(PRACA) < 13.0 or p.distance_to(CIRCULO) < 13.0 or absf(p.y - riacho(p.x)) < 5.0:
			continue
		var y: float = altura(p.x, p.y)
		if y < -0.3 or y > 17.0:
			continue
		var livre: bool = true
		for o in obstaculos:
			if p.distance_to(Vector2(o.x, o.y)) < o.z + 3.4:
				livre = false
				break
		for s: Vector3 in Jogo.SOMBRAS:
			if p.distance_to(Vector2(s.x, s.z)) < 7.0:
				livre = false
		if not livre:
			continue
		var h: float = rng.randf_range(3.6, 6.2) if jogavel else rng.randf_range(5.0, 8.5)
		var xf := Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * h * 0.17), Vector3(p.x, y - 0.1, p.y))
		if not jogavel:
			longe.append(xf)
		elif dentro % 3 == 0:
			troncos.append(xf)
		else:
			copas.append(xf)
		if jogavel:
			dentro += 1
			_cilindro(p.x, p.y, h * 0.075)
	_copias(velha(true), null, longe, [], 0.0, false)
	_copias(velha(false), null, troncos, [], 0.0, true)
	_copias(velha(true), null, copas, [], 0.0, true)

	# capim e flores em blocos, para o celular só desenhar os de perto
	var mat_capim: ShaderMaterial = _folha("capim", 0.16, 1.9)
	var mat_flor := Forma.material(Forma.FOSCO).duplicate() as StandardMaterial3D
	mat_flor.vertex_color_is_srgb = true
	for bx in 6:
		for bz in 9:
			var tufos: Array[Transform3D] = []
			var cores: Array[Color] = []
			var flores: Array[Transform3D] = []
			var cf: Array[Color] = []
			for i in 85:
				var p := Vector2(-40 + (bx + rng.randf()) * 15.0, -84 + (bz + rng.randf()) * 16.2)
				var y: float = altura(p.x, p.y)
				if y < -0.35 or perto_caminho(p) < 2.6 or p.distance_to(PRACA) < 9.6 or p.distance_to(CIRCULO) < 9.8:
					continue
				var em_casa: bool = false
				for c: Array in CASAS:
					em_casa = em_casa or p.distance_to(Vector2(c[0], c[1])) < 3.3
				if em_casa:
					continue
				if i % 6 == 0:
					flores.append(_solta(Vector3(p.x, y, p.y), rng.randf_range(0.8, 1.35), rng))
					cf.append([Color(0.35, 0.08, 0.1), Color(0.4, 0.36, 0.3), Color(0.45, 0.44, 0.46), Color(0.22, 0.14, 0.3), Color(0.35, 0.2, 0.1)][rng.randi() % 5])
				else:
					tufos.append(_solta(Vector3(p.x, y - 0.06, p.y), rng.randf_range(0.5, 1.05), rng))
					cores.append(Color(0.42, 0.62, 0.14).lerp(Color(0.72, 0.78, 0.2), rng.randf()))
			_copias(_tufo(), mat_capim, tufos, cores, 46.0, false)
			_copias(_flor(), mat_flor, flores, cf, 42.0, false)
	# pedras soltas
	var f := _forma()
	for i in 46:
		var p := Vector2(rng.randf_range(-36, 46), rng.randf_range(-80, 12))
		if perto_caminho(p) < 3.4 or p.distance_to(CIRCULO) < 11.0:
			continue
		var t: float = rng.randf_range(0.25, 1.2)
		f.pedra(i % 3, Vector3.ONE * snappedf(t, 0.2), no_chao(p.x, p.y) + Vector3(0, t * 0.15, 0), PEDRA.lerp(Color(0.5, 0.42, 0.62), rng.randf() * 0.6), Vector3(0, rng.randf() * 360.0, 0))
		if t > 0.65:
			_cilindro(p.x, p.y, t * 0.85, 2.0)
	# ruínas no campo
	for r: Array in [[-24.0, -30.0], [26.0, -44.0], [14.0, -20.0]]:
		for k in 4:
			var p := Vector2(float(r[0]) + cos(k * 1.7) * 3.6, float(r[1]) + sin(k * 1.7) * 3.6)
			var alto: float = 1.0 + 0.8 * ((k * 2) % 3)
			f.cil(0.46, 0.42, alto, no_chao(p.x, p.y) + Vector3(0, alto * 0.5 - 0.1, 0), PEDRA.lightened(0.15), Vector3(k * 2.0, 0, 3 - k * 2), Forma.FOSCO, 10)
			f.caixa(Vector3(1.15, 0.26, 1.15), no_chao(p.x, p.y) + Vector3(0, 0.05, 0), PEDRA, Vector3.ZERO, 0.05)
			_cilindro(p.x, p.y, 0.55, 2.6)
	f.no(self)


static func _tronco() -> CylinderMesh:
	var tronco := CylinderMesh.new()
	tronco.bottom_radius = 1.25
	tronco.top_radius = 0.6
	tronco.height = 1.45
	tronco.radial_segments = 8
	tronco.rings = 1
	return tronco


static func _casca() -> StandardMaterial3D:
	var casca := StandardMaterial3D.new()
	casca.albedo_texture = load("res://assets/texturas/detalhe.jpg") as Texture2D
	casca.albedo_color = Color(0.5, 0.33, 0.23)
	casca.uv1_scale = Vector3(2, 3, 1)
	casca.roughness = 1.0
	return casca


static func _solta(pos: Vector3, s: float, rng: RandomNumberGenerator) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * s), pos)


static func _folha(foto: String, vento: float, forca: float) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://assets/shaders/folha.gdshader") as Shader
	m.set_shader_parameter("foto", load("res://assets/texturas/%s.png" % foto))
	m.set_shader_parameter("vento", vento)
	m.set_shader_parameter("forca", forca)
	m.set_shader_parameter("amassa", 1.0 if foto == "capim" else 0.0)
	return m


func _copias(malha: Mesh, mat: Material, xfs: Array[Transform3D], cores: Array[Color], alcance: float, sombra: bool) -> void:
	if Chegada.tem() and not Chegada.ligada: # tira o que cairia no meio da trilha nova
		for i in range(xfs.size() - 1, -1, -1):
			if Chegada.atrapalha(xfs[i].origin):
				xfs.remove_at(i)
				if i < cores.size():
					cores.remove_at(i)
	if xfs.is_empty():
		return
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = not cores.is_empty()
	mm.mesh = malha
	mm.instance_count = xfs.size()
	var centro := Vector3.ZERO
	for x in xfs:
		centro += x.origin / xfs.size()
	if alcance <= 0.0:
		centro = Vector3.ZERO
	for i in xfs.size():
		mm.set_instance_transform(i, Transform3D(xfs[i].basis, xfs[i].origin - centro))
		if mm.use_colors:
			mm.set_instance_color(i, cores[i].srgb_to_linear() if mat is ShaderMaterial else cores[i])
	var n := MultiMeshInstance3D.new()
	n.multimesh = mm
	n.material_override = mat
	n.position = centro
	n.visibility_range_end = alcance
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if sombra else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(n)


static func _carta(st: SurfaceTool, a: Vector3, b: Vector3, sobe: Vector3, n: Vector3) -> void:
	var v: Array[Vector3] = [a, b, b + sobe, a, b + sobe, a + sobe]
	var uv: Array[Vector2] = [Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 1), Vector2(1, 0), Vector2(0, 0)]
	for i: int in [0, 2, 1, 3, 5, 4, 0, 1, 2, 3, 4, 5]: # frente e verso
		st.set_normal(n)
		st.set_uv(uv[i])
		st.add_vertex(v[i])


static func _tufo() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 2:
		var lado: Vector3 = Vector3.RIGHT.rotated(Vector3.UP, PI * 0.5 * i + 0.4) * 0.6
		_carta(st, -lado, lado, Vector3(0, 0.95, 0), Vector3.UP)
	return st.commit()


## Copa redonda feita de galhos em volta de uma bola.
static func _copa() -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 16:
		var y: float = 1.0 - 1.7 * i / 15.0
		var a: float = i * 2.399
		var r: float = sqrt(maxf(1.0 - y * y, 0.0))
		var fora := Vector3(cos(a) * r, y, sin(a) * r)
		var u: Vector3 = fora.cross(Vector3(0.3, 1.0, 0.2)).normalized().rotated(fora, rng.randf_range(-0.6, 0.6)) * 0.72
		var w: Vector3 = (u.cross(fora).normalized() + fora * 0.35).normalized() * 0.72
		_carta(st, fora * 0.55 - u - w, fora * 0.55 + u - w, w * 2.0, (fora + Vector3(0, 0.5, 0)).normalized())
	return st.commit()


## Flor simples: a cor das pétalas vem de cada cópia (o caule fica na sombra do capim).
static func _flor() -> ArrayMesh:
	var f := Forma.new()
	for i in 5:
		var a: float = TAU * i / 5.0
		f.caixa(Vector3(0.12, 0.035, 0.09), Vector3(cos(a) * 0.085, 0.42, sin(a) * 0.085), Color.WHITE, Vector3(0, -rad_to_deg(a), 14), 0.0)
	f.cil(0.05, 0.035, 0.05, Vector3(0, 0.44, 0), Color(1.0, 0.9, 0.5), Vector3.ZERO, Forma.FOSCO, 6)
	f.cil(0.015, 0.015, 0.42, Vector3(0, 0.21, 0), Color(0.35, 0.45, 0.25), Vector3.ZERO, Forma.FOSCO, 4)
	return f.malha()


func _process(_dt: float) -> void:
	_tochas()
	var t: float = Time.get_ticks_msec() * 0.001
	if not _fechando and fenda_ceu != null:
		fenda_ceu.scale.x = 1.0 + 0.1 * sin(t * 1.3)
	for p in _ponteiros:
		p.rotation.z = t * float(p.get_meta("rapidez"))
	if sol_parado != null: # treme, mas não sai do lugar
		sol_parado.rotation.z = 0.02 * sin(t * 9.0) * maxf(0.0, sin(t * 0.7))
	for portal: Node3D in _portais.values():
		for i in 3:
			(portal.get_child(i) as Node3D).rotation = Vector3(PI * 0.5, 0, t * (0.7 + i * 0.6) * (1.0 if i % 2 == 0 else -1.0))
	if fenda_chao != null:
		fenda_chao.scale = Vector3(1.0 + 0.2 * sin(t * 2.6), 1.0 + 0.03 * sin(t * 1.9), 1.0)
