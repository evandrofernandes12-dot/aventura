class_name Grito
extends Node3D
## Anel de som que sai da boca do Devorador, cresce e vai até o herói. Role, saia do caminho ou levante o escudo.

static var _malha: TorusMesh
var jogo: Jogo
var _rumo := Vector3.FORWARD
var _rapidez: float = 13.0
var _raio: float = 0.35
var _ida: float = 0.0
var _rajada: Dictionary # os anéis do mesmo grito só acertam uma vez
var _mat: StandardMaterial3D


static func solta(j: Jogo, de: Vector3, ate: Vector3, rajada: Dictionary, rapidez: float = 13.0) -> Grito:
	var g := Grito.new()
	g.jogo = j
	g._rajada = rajada
	g._rapidez = rapidez
	g._rumo = (ate - de).normalized()
	j.add_child(g)
	g.global_position = de
	g.look_at(de + g._rumo)
	return g


func _ready() -> void:
	if _malha == null:
		_malha = TorusMesh.new()
		_malha.inner_radius = 0.93
		_malha.outer_radius = 1.0
		_malha.rings = 36
		_malha.ring_segments = 4
	_mat = Mundo.luz(Color(0.95, 0.74, 0.55), 0.75, 0.75).duplicate() as StandardMaterial3D
	for k in 2: # um anel forte e outro mais fino logo atrás
		var m := MeshInstance3D.new()
		m.mesh = _malha
		m.material_override = _mat
		m.rotation_degrees.x = 90.0
		m.scale = Vector3.ONE * (1.0 - 0.22 * k)
		m.position.z = 0.28 * k
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(m)
	scale = Vector3.ONE * _raio


func _physics_process(dt: float) -> void:
	_ida += _rapidez * dt
	_raio = minf(1.9, 0.35 + _ida * 0.17)
	global_position += _rumo * _rapidez * dt
	var chao: float = Mundo.altura(global_position.x, global_position.z)
	if global_position.y < chao + 0.95: # rente ao chão, segue reto e levanta pó
		global_position.y = chao + 0.95
		if absf(_rumo.y) > 0.01:
			_rumo = Vector3(_rumo.x, 0, _rumo.z).normalized()
			look_at(global_position + _rumo)
		if randf() < dt * 14.0:
			Efeito.poeira(jogo, Vector3(global_position.x, chao, global_position.z), 3, 1.6)
	scale = Vector3.ONE * _raio
	_mat.albedo_color.a = 0.75 * smoothstep(2.0, 5.5, global_position.distance_to(jogo.camera.global_position)) * (1.0 - smoothstep(12.0, 18.0, _ida))
	var h: Heroi = jogo.heroi
	var q: Vector3 = h.global_position + Vector3(0, 0.9, 0) - global_position
	var fundo: float = q.dot(_rumo)
	if not _rajada.has("bateu") and absf(fundo) < 0.6 and (q - _rumo * fundo).length() < _raio + 0.25 and not h.invulneravel():
		_rajada["bateu"] = true
		h.recebe(2, global_position - _rumo * 3.0)
		jogo.camera.treme(0.5)
	if _ida > 18.0:
		queue_free()
