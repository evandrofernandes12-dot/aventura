class_name Tentaculo
extends Node3D
## Um braço do Kraken. Sai do chão, avisa com a faixa vermelha, desaba e fica preso um instante. Também varre a arena.
## modos: some → ergue → solto → arma → bate → preso → volta · varre: deita → varre → volta · morre

const COMP: float = 14.6
const N: int = 12
var jogo: Jogo
var base := Vector3.ZERO
var fora: float = 0.0 # 0 = dentro do chão
var modo: String = "some"
var t: float = 0.0
var aviso: float = 1.0
var solta: float = 2.2 # quanto tempo fica preso
var dir := Vector3.BACK # para onde desaba
var frente_dele := Vector3.BACK # para onde pende quando está solto
var acertou: bool = false
var _de: float = 0.0
var _ate: float = 0.0
var _dura: float = 1.4
var _p: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO]
var _esq: Skeleton3D
var malha: MeshInstance3D
var pele: ShaderMaterial
var _faixa: MeshInstance3D
var _enche: MeshInstance3D
var _semente: float = 0.0
static var _guardado: PackedScene


func _ready() -> void:
	_semente = randf() * 9.0
	if _guardado == null:
		_guardado = load("res://assets/feras/tentaculo.glb")
	var c: Node3D = _guardado.instantiate()
	add_child(c)
	_esq = c.find_children("*", "Skeleton3D", true, false)[0]
	malha = c.find_children("*", "MeshInstance3D", true, false)[0]
	malha.extra_cull_margin = 16.0
	malha.visibility_range_end = 80.0
	pele = ShaderMaterial.new()
	pele.shader = load("res://assets/shaders/fera.gdshader") as Shader
	pele.set_shader_parameter("escama", load("res://assets/feras/casca.png"))
	for q: Array in [["tubo", 1.0], ["tamanho", 0.45], ["relevo", 0.9], ["molhado", 1.0], ["fino", -99.0], ["tinta", Color(1.5, 1.3, 1.35)], ["borda", Vector3(0.12, 0.3, 0.32)]]:
		pele.set_shader_parameter(q[0], q[1])
	malha.material_override = pele
	for k in 2:
		var mi := MeshInstance3D.new()
		var b := BoxMesh.new()
		b.size = Vector3(1, 0.06, 1)
		mi.mesh = b
		mi.material_override = Mundo.luz(Color(0.95, 0.1, 0.05), 0.7, 0.28 if k == 0 else 0.5)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.visible = false
		add_child(mi)
		if k == 0:
			_faixa = mi
		else:
			_enche = mi
	_p = _quer()
	_pose()
	malha.visible = false


func _muda(m: String) -> void:
	modo = m
	t = 0.0
	acertou = false


func livre() -> bool:
	return modo == "solto"


func ergue() -> void:
	if modo == "some":
		_muda("ergue")
		Som.toca("tentaculo", -5.0, 0.9)
		Efeito.poeira(jogo, base, 18, 3.2)


func bate(d: Vector3, espera: float, quanto: float, presa: float) -> void:
	dir = Vector3(d.x, 0, d.z).normalized()
	aviso = quanto
	solta = presa
	_muda("arma")
	t = -espera


func varre(de: float, ate: float, dura: float, quanto: float) -> void:
	_de = de
	_ate = ate
	_dura = dura
	aviso = quanto
	dir = Vector3(sin(de), 0, cos(de))
	_muda("deita")


func recolhe() -> void:
	if modo != "some":
		_muda("volta")


func _chao(p: Vector3) -> Vector3:
	return Mundo.no_chao(p.x, p.z)


## Distância do herói até o braço deitado, só no plano do chão.
func longe(p: Vector3) -> float:
	var q: Vector2 = Geometry2D.get_closest_point_to_segment(Vector2(p.x, p.z), Vector2(base.x, base.z), Vector2(base.x + dir.x * COMP, base.z + dir.z * COMP))
	return q.distance_to(Vector2(p.x, p.z))


func perto(p: Vector3) -> Vector3:
	var q: Vector2 = Geometry2D.get_closest_point_to_segment(Vector2(p.x, p.z), Vector2(base.x + dir.x * 3.0, base.z + dir.z * 3.0), Vector2(base.x + dir.x * COMP * 0.93, base.z + dir.z * COMP * 0.93))
	return Mundo.no_chao(q.x, q.y)


func _quer() -> Array[Vector3]:
	var tm: float = Time.get_ticks_msec() * 0.001 + _semente
	var f: Vector3 = dir if modo not in ["solto", "ergue", "some"] else frente_dele
	var l: Vector3 = f.cross(Vector3.UP)
	var b: Vector3 = base
	match modo:
		"arma":
			var k: float = smoothstep(0.0, 0.5, t)
			var tr: Vector3 = l * sin(t * 40.0) * 0.12 * k
			return [b - Vector3(0, 1.2, 0), b + Vector3(0, 5.0, 0) - f * 0.6, b + Vector3(0, 9.8, 0) - f * 2.4 * k + tr, b + Vector3(0, 12.4, 0) - f * 3.6 * k + tr]
		"bate", "preso", "varre", "deita":
			var alto: float = 0.55 if modo in ["bate", "preso"] else 1.05
			var mexe: Vector3 = l * sin(tm * 9.0) * (0.25 if modo == "preso" else 0.0)
			var q3: Vector3 = _chao(b + f * COMP) + Vector3(0, alto * 0.8, 0) + mexe
			return [b - Vector3(0, 1.0, 0), _chao(b + f * 2.6) + Vector3(0, 2.3, 0), _chao(b + f * 9.0) + Vector3(0, alto, 0) - mexe, q3]
	var s: float = sin(tm * 0.9)
	return [b - Vector3(0, 1.2, 0), b + Vector3(0, 4.6, 0) - f * 0.8 + l * s * 0.7, b + Vector3(0, 9.2, 0) + f * 1.0 - l * s * 1.7, b + Vector3(0, 8.6, 0) + f * 4.6 + l * sin(tm * 1.3) * 2.6]


func _physics_process(dt: float) -> void:
	if modo == "some":
		malha.visible = false
		return
	malha.visible = true
	t += dt
	var h: Heroi = jogo.heroi
	var vivo: bool = h.livre and h.vida > 0
	var alto: float = h.global_position.y - Mundo.altura(h.global_position.x, h.global_position.z)
	var rapido: float = 4.0
	var sai: float = 1.0
	match modo:
		"ergue":
			if t > 1.1:
				_muda("solto")
		"arma":
			rapido = 7.0
			if t > aviso:
				_muda("bate")
				Som.toca("tentaculo", -4.0, 1.4)
		"bate":
			rapido = 24.0
			if t > 0.17 and not acertou:
				acertou = true
				Som.toca("fenda", 0.0, 0.7)
				Som.toca("quebra", -4.0, 0.7)
				jogo.camera.treme(0.5)
				for k in 4:
					Efeito.poeira(jogo, _chao(base + dir * (3.0 + k * 3.4)), 8, 2.8)
				if vivo and longe(h.global_position) < 1.45 and alto < 2.0:
					h.recebe(2, perto(h.global_position) - dir)
			if t > 0.3:
				_muda("preso")
		"preso":
			rapido = 12.0
			if t > solta:
				_muda("volta")
		"deita":
			rapido = 6.0
			if t > aviso:
				_muda("varre")
				Som.toca("tentaculo", 0.0, 0.7)
		"varre":
			rapido = 30.0
			var a: float = lerpf(_de, _ate, smoothstep(0.0, 1.0, t / _dura))
			dir = Vector3(sin(a), 0, cos(a))
			if fmod(t, 0.12) < dt:
				Efeito.poeira(jogo, _chao(base + dir * randf_range(6.0, 14.0)), 5, 2.2)
			if not acertou and vivo and longe(h.global_position) < 1.25 and alto < 1.9:
				acertou = h.recebe(2, perto(h.global_position)) != ""
			if t > _dura:
				_muda("volta")
		"volta":
			rapido = 4.5
			if t > 0.9:
				_muda("solto")
		"morre":
			rapido = 1.6
			sai = 1.0 - smoothstep(0.6, 2.4, t)
			if t > 2.5:
				modo = "some"
	fora = lerpf(fora, sai, 1.0 - exp(-3.5 * dt)) if modo != "morre" else sai
	var q: Array[Vector3] = _quer()
	for i in 4:
		q[i] += Vector3(0, -14.0 * (1.0 - fora), 0)
		_p[i] = _p[i].lerp(q[i], 1.0 - exp(-rapido * dt))
	_pose()
	_marca()


func some() -> void: # volta para dentro do chão
	if modo not in ["some", "morre"]:
		_muda("morre")


func _pose() -> void:
	var f: Vector3 = dir if modo not in ["solto", "ergue", "some"] else frente_dele
	for i in N:
		var k: float = i / float(N)
		var a: Vector3 = _p[0].bezier_interpolate(_p[1], _p[2], _p[3], k)
		var b: Vector3 = _p[0].bezier_interpolate(_p[1], _p[2], _p[3], minf(1.0, k + 0.06))
		var z: Vector3 = (b - a).normalized() if a.distance_to(b) > 0.001 else Vector3.UP
		var y: Vector3 = Vector3.UP * z.dot(f) - f * z.y # ventosas sempre viradas para a presa
		y = (y - z * y.dot(z))
		y = y.normalized() if y.length() > 0.01 else Vector3.UP
		_esq.set_bone_global_pose(i, Transform3D(Basis(y.cross(z), y, z), a))


func _marca() -> void:
	var liga: bool = modo == "arma" and t > 0.0
	_faixa.visible = liga
	_enche.visible = liga
	if not liga:
		return
	var k: float = clampf(t / aviso, 0.02, 1.0)
	var a: Vector3 = _chao(base + dir * 2.0)
	var b: Vector3 = _chao(base + dir * COMP)
	var z: Vector3 = (b - a).normalized()
	var x: Vector3 = Vector3.UP.cross(z).normalized()
	for m: Array in [[_faixa, 2.6], [_enche, 2.6 * k]]:
		(m[0] as MeshInstance3D).global_transform = Transform3D(Basis(x * float(m[1]), z.cross(x), z * a.distance_to(b)), (a + b) * 0.5 + Vector3(0, 0.22, 0))
