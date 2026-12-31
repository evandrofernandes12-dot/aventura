class_name Pegadas
extends Node3D
## O chão reage a quem passa: pegadas, sombra embaixo dos pés, capim que deita, folhas, neve e areia que sobem.

const QUANTAS: int = 90
const DURA: float = 14.0
const FORCA: Array[float] = [0.75, 1.0, 0.75, 1.0, 0.0, 0.5, 0.8, 0.5] # por lugar: vila, neve, selva, deserto, ilhas, torre
var jogo: Jogo
var _marcas: MultiMesh
var _sombras: MultiMesh
var _idade := PackedFloat32Array()
var _peso := PackedFloat32Array()
var _tipo := PackedFloat32Array()
var _lado := PackedFloat32Array()
var _n: int = 0
var _bafo: float = 2.0
var _trovoada_andou: float = 0.0
var _trovoada_ant := Vector3.ZERO
var _rex_andou: float = 0.0
var _rex_ant := Vector3.ZERO
var _limpa: int = 0


func _ready() -> void:
	_marcas = _folha(QUANTAS, 1)
	_sombras = _folha(48, 0)
	_idade.resize(QUANTAS)
	_peso.resize(QUANTAS)
	_tipo.resize(QUANTAS)
	_lado.resize(QUANTAS)
	_idade.fill(DURA)


func _folha(n: int, ordem: int) -> MultiMesh:
	var q := QuadMesh.new()
	q.size = Vector2.ONE
	q.orientation = PlaneMesh.FACE_Y
	var m := ShaderMaterial.new()
	m.shader = load("res://assets/shaders/marca.gdshader") as Shader
	m.render_priority = ordem - 2
	m.set_shader_parameter("cor", [Color(0.12, 0.09, 0.05), Color(0.3, 0.4, 0.68), Color(0.1, 0.08, 0.04), Color(0.36, 0.18, 0.08), Color(0.1, 0.1, 0.2), Color(0.1, 0.1, 0.2), Color(0.03, 0.07, 0.08), Color(0.04, 0.05, 0.06)][Mundo.regiao])
	m.set_shader_parameter("brilho", [Color(0.8, 0.75, 0.55), Color(1, 1, 1), Color(0.7, 0.7, 0.45), Color(1.0, 0.86, 0.6), Color.WHITE, Color.WHITE, Color(0.4, 0.6, 0.6), Color(0.4, 0.5, 0.55)][Mundo.regiao])
	m.set_shader_parameter("relevo", [0.25, 0.85, 0.2, 0.6, 0.0, 0.0, 0.5, 0.2][Mundo.regiao])
	q.material = m
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = q
	mm.instance_count = n
	for i in n:
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * 0.001), Vector3(0, -90, 0)))
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.custom_aabb = AABB(Vector3(-200, -60, -200), Vector3(400, 120, 400))
	add_child(mi)
	return mm


## Que chão é este? "pedra" em praça, ponte, pedra e ilha calçada.
static func chao(p: Vector3) -> String:
	var q := Vector2(p.x, p.z)
	if Mundo.regiao == 5: # cada ilha tem o chão da sua época
		var i: int = 0
		for k in Torre.ILHAS.size():
			if q.distance_to(Vector2(Torre.ILHAS[k].x, Torre.ILHAS[k].y)) < Torre.ILHAS[k].z:
				i = k
		return ["pedra", "pedra", "neve", "grama", "areia", "grama", "pedra"][i]
	if Mundo.regiao == 7:
		return "pedra"
	if Mundo.regiao == 6:
		return "areia"
	if Mundo.regiao == 4:
		return "pedra" if Mundo.perto_caminho(q) < 1.9 or q.distance_to(Futuro.ARENA) < 17.0 or q.distance_to(Mundo.PRACA) < 7.0 else "grama"
	if Mundo.regiao == 0 and p.y < -1.0 or Mundo.regiao == 3 and p.y < -0.1:
		return "agua"
	if absf(p.y - Mundo.altura(p.x, p.z)) > 0.3 or q.distance_to(Mundo.PRACA) < 7.8 or q.distance_to(Mundo.CIRCULO) < Mundo.RAIO_CIRCULO:
		return "pedra"
	if Mundo.regiao == 1:
		return "neve"
	if Mundo.regiao == 3:
		return "areia"
	return "terra" if Mundo.perto_caminho(q) < 2.2 else "grama"


## Um pé tocou o chão. tipo 1 = bota, 2 = pata de bicho.
func pisa(p: Vector3, giro: float, lado: float, tam: float, tipo: int = 1) -> void:
	var piso: String = chao(p)
	if tipo == 1:
		if piso in ["neve", "areia", "grama", "agua"]:
			Som.toca("passo_" + piso, -9.0, randf_range(0.9, 1.1))
		else:
			Som.toca("passo%d" % (1 if lado < 0.0 else 2), -9.0, randf_range(0.93, 1.07))
		if piso == "agua":
			Efeito.solta(jogo, p + Vector3(0, 0.25, 0), "agua", 7)
		elif piso == "neve":
			Efeito.solta(jogo, p, "neve", 4)
		elif piso == "areia":
			Efeito.solta(jogo, p, "areia", 3)
		elif piso == "grama" and _n % 2 == 0:
			Efeito.solta(jogo, p, "folha", 3)
	var forca: float = FORCA[Mundo.regiao] * (0.5 if piso == "grama" else 1.0)
	_n += 1
	if piso in ["pedra", "agua"] or forca <= 0.0:
		return
	var i: int = _n % QUANTAS
	var e: float = 0.4 # inclinação do terreno, para a marca não flutuar
	var n := Vector3(Mundo.altura(p.x - e, p.z) - Mundo.altura(p.x + e, p.z), 2.0 * e, Mundo.altura(p.x, p.z - e) - Mundo.altura(p.x, p.z + e)).normalized()
	var f := Vector3(-sin(giro), 0, -cos(giro))
	var x: Vector3 = f.cross(n).normalized()
	var z: Vector3 = x.cross(n).normalized()
	_marcas.set_instance_transform(i, Transform3D(Basis(x * tam * 0.62, n, z * tam), p + x * lado * tam * (0.27 if tipo == 1 else 0.0) + n * (0.03 if tipo == 1 else 0.05)))
	_idade[i] = 0.0
	_peso[i] = forca
	_tipo[i] = tipo
	_lado[i] = lado
	_marcas.set_instance_custom_data(i, Color(tipo, forca, lado, 0))


func anima(dt: float) -> void:
	var h: Heroi = jogo.heroi
	RenderingServer.global_shader_parameter_set("quem_passa", h.global_position)
	for i in QUANTAS:
		if _idade[i] < DURA:
			_idade[i] += dt
			if (i + _limpa) % 6 == 0 or _idade[i] >= DURA:
				_marcas.set_instance_custom_data(i, Color(_tipo[i], _peso[i] * (1.0 - smoothstep(DURA * 0.55, DURA, _idade[i])), _lado[i], 0))
	_limpa += 1
	if is_instance_valid(jogo.trovoada): # patas grandes
		var p: Vector3 = jogo.trovoada.global_position
		_trovoada_andou += Vector2(p.x - _trovoada_ant.x, p.z - _trovoada_ant.z).length()
		_trovoada_ant = p
		if _trovoada_andou > 1.0:
			_trovoada_andou = 0.0
			var s: float = 1.0 if _n % 2 == 0 else -1.0
			pisa(p + Vector3(cos(jogo.trovoada.rotation.y), 0, -sin(jogo.trovoada.rotation.y)) * s * 0.55, jogo.trovoada.rotation.y, s, 0.75, 2)
	if is_instance_valid(jogo.chefe) and jogo.chefe is Rex:
		var p: Vector3 = jogo.chefe.global_position
		_rex_andou += Vector2(p.x - _rex_ant.x, p.z - _rex_ant.z).length()
		_rex_ant = p
		if _rex_andou > 2.0:
			_rex_andou = 0.0
			Efeito.poeira(jogo, p, 4, 1.2)
	if Mundo.regiao == 1 and h.vida > 0: # bafo no frio
		_bafo -= dt
		if _bafo <= 0.0:
			_bafo = 1.1 if h.velocity.length() > 3.0 else 2.4
			Efeito.bafo(jogo, h.global_position + Vector3(0, 1.36, 0) + h.frente() * 0.34, h.frente())
	_sombra_dos_pes()


func _sombra_dos_pes() -> void:
	var i: int = 0
	var h: Heroi = jogo.heroi
	var r := PhysicsRayQueryParameters3D.create(h.global_position + Vector3(0, 0.6, 0), h.global_position - Vector3(0, 14, 0), 1, [h.get_rid()])
	var bate: Dictionary = h.get_world_3d().direct_space_state.intersect_ray(r)
	if not bate.is_empty() and h.montaria == null:
		var alto: float = maxf(0.0, h.global_position.y - (bate["position"] as Vector3).y)
		_poe(i, bate["position"], bate["normal"], 1.05 + alto * 0.12, 0.85 / (1.0 + alto * 0.3))
		i += 1
	for b in jogo.aldeoes:
		_poe(i, b.global_position, Vector3.UP, 1.0, 0.7)
		i += 1
	for s in jogo.sombras:
		if i < 46 and is_instance_valid(s) and s.visible and not (s is Naja):
			var p: Vector3 = s.global_position
			p.y = Mundo.altura(p.x, p.z)
			if p.y > -20.0:
				_poe(i, p, Vector3.UP, 1.5 * s.tamanho if s.nome_chefe == "" else 1.7 * s.tamanho, 0.55)
				i += 1
	if is_instance_valid(jogo.trovoada):
		_poe(i, jogo.trovoada.global_position, Vector3.UP, 3.2, 0.55)
		i += 1
	while i < 48:
		_poe(i, Vector3(0, -90, 0), Vector3.UP, 0.001, 0.0)
		i += 1


func _poe(i: int, p: Vector3, n: Vector3, tam: float, forca: float) -> void:
	var x: Vector3 = n.cross(Vector3.FORWARD).normalized()
	_sombras.set_instance_transform(i, Transform3D(Basis(x * tam, n, x.cross(n) * tam), p + n * 0.045))
	_sombras.set_instance_custom_data(i, Color(0, forca, 1, 0))
