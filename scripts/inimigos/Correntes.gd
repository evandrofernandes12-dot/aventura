class_name Correntes
extends MultiMeshInstance3D
## Correntes de elos: penduradas entre um poste e o corpo do bicho; quando arrebentam, os elos voam e caem.

const ELOS: int = 15
var ancoras: Array[Vector3] = []
var ponta: Callable # (i) -> onde a corrente prende no corpo
var folga: float = 0.5 # barriga da corrente, em metros
var _solta: Array[float] = []
var _p := PackedVector3Array()
var _v := PackedVector3Array()
var _postes: Array[Node3D] = []


func monta(onde: Array[Vector3], onde_prende: Callable) -> void:
	ancoras = onde
	ponta = onde_prende
	top_level = true
	global_transform = Transform3D.IDENTITY
	var elo := TorusMesh.new()
	elo.inner_radius = 0.085
	elo.outer_radius = 0.16
	elo.rings = 12
	elo.ring_segments = 6
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.42, 0.4, 0.52)
	m.metallic = 0.55
	m.roughness = 0.38
	m.emission_enabled = true
	m.emission = Color(0.2, 0.08, 0.36)
	elo.material = m
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.mesh = elo
	multimesh.instance_count = ELOS * ancoras.size()
	custom_aabb = AABB(ancoras[0] - Vector3(30, 10, 30), Vector3(60, 40, 60))
	_p.resize(multimesh.instance_count)
	_v.resize(multimesh.instance_count)
	for a in ancoras:
		_solta.append(-1.0)
		var chao: float = Mundo.altura(a.x, a.z)
		var alto: float = a.y - chao
		var n := Node3D.new() # poste de ferro com o cristal da Rainha
		n.top_level = true
		add_child(n)
		n.global_position = Vector3(a.x, chao, a.z)
		var f := Forma.new()
		f.cil(0.75, 0.55, 0.45, Vector3(0, 0.15, 0), Color(0.3, 0.28, 0.38), Vector3.ZERO, Forma.FOSCO, 8)
		f.cil(0.27, 0.2, alto + 0.5, Vector3(0, alto * 0.5, 0), Color(0.36, 0.33, 0.46), Vector3.ZERO, Forma.METAL, 8)
		f.anel(0.2, 0.4, Vector3(0, alto, 0), Boneco.LATAO, Vector3.ZERO, Forma.METAL)
		f.cil(0.26, 0.0, 0.7, Vector3(0, alto + 0.6, 0), Boneco.VIOLETA, Vector3.ZERO, Forma.BRILHO, 6)
		f.no(n)
		_postes.append(n)
	_physics_process(0.0)


func inteiras() -> int:
	return _solta.count(-1.0)


func arrebenta(i: int, jogo: Node) -> void:
	if _solta[i] >= 0.0:
		return
	_solta[i] = 0.0
	for k in ELOS:
		_v[i * ELOS + k] = Vector3(randf_range(-4, 4), randf_range(1.5, 7.0), randf_range(-4, 4))
	var meio: Vector3 = _p[i * ELOS + ELOS - 2]
	Efeito.faisca(jogo, meio, Color(1.0, 0.85, 0.5), 30)
	Som.toca("corrente", 0.0, randf_range(0.85, 1.05))
	Som.toca("escudo", -4.0, 0.7)
	var n: Node3D = _postes[i]
	var fora: Vector3 = (n.global_position - meio).normalized()
	var t: Tween = n.create_tween()
	t.tween_property(n, "rotation", Vector3(-fora.z, 0, fora.x) * 1.35, 0.5).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	t.tween_interval(3.0)
	t.tween_property(n, "position:y", n.position.y - 2.5, 1.2)


func _physics_process(dt: float) -> void:
	var acabou: bool = true
	for i in ancoras.size():
		var a: Vector3 = ancoras[i]
		if _solta[i] < 0.0:
			acabou = false
			var b: Vector3 = ponta.call(i)
			for k in ELOS:
				var u: float = (k + 0.5) / ELOS
				_p[i * ELOS + k] = a.lerp(b, u) - Vector3(0, folga * 4.0 * u * (1.0 - u), 0)
			for k in ELOS:
				var q: int = i * ELOS + k
				var v: Vector3 = (_p[q + 1] - _p[q]) if k < ELOS - 1 else (_p[q] - _p[q - 1])
				var x: Vector3 = v.normalized()
				var lado: Vector3 = x.cross(Vector3.UP if absf(x.y) < 0.95 else Vector3.RIGHT).normalized().rotated(x, PI * 0.5 * (k % 2))
				multimesh.set_instance_transform(q, Transform3D(Basis(x * maxf(1.0, v.length() / 0.24), lado, x.cross(lado)), _p[q]))
			continue
		_solta[i] += dt
		if _solta[i] > 5.0:
			continue
		acabou = false
		for k in ELOS:
			var q: int = i * ELOS + k
			_v[q].y -= 20.0 * dt
			var p: Vector3 = _p[q] + _v[q] * dt
			var chao: float = Mundo.altura(p.x, p.z) + 0.08
			if p.y < chao:
				p.y = chao
				_v[q] = Vector3(_v[q].x * 0.4, -_v[q].y * 0.3 if _v[q].y < -2.0 else 0.0, _v[q].z * 0.4)
			_p[q] = p
			var anda: float = _solta[i] * (6.0 if _v[q].length() > 0.5 else 0.0)
			var s: float = 1.0 - smoothstep(4.0, 5.0, _solta[i])
			multimesh.set_instance_transform(q, Transform3D(Basis.from_euler(Vector3(anda + k, k * 2.0, anda * 0.7 if anda > 0.0 else 0.2)).scaled(Vector3.ONE * maxf(0.001, s)), p))
	if acabou:
		queue_free()
