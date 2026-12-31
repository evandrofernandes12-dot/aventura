class_name Perigo
extends Node3D
## Golpe que nasce do chão: o círculo vermelho avisa, enche e estoura. Usado pelo cenário e pelos chefões.
## tipo: "fenda" (cristal violeta), "gelo", "areia" ou "luz" (feixe que cai do céu)

var jogo: Jogo
var tipo: String = "fenda"
var raio: float = 1.45
var tempo: float = 1.2
var t: float = 0.0
var _corpo: MeshInstance3D
var _cheio: MeshInstance3D
var _estourou: bool = false
static var _malha: Dictionary = {}


static func nasce(j: Jogo, p: Vector3, qual: String, atraso: float = 0.0, demora: float = 1.2, r: float = 1.45) -> Perigo:
	var n := Perigo.new()
	n.jogo = j
	n.tipo = qual
	n.tempo = demora
	n.raio = r
	n.t = -atraso
	j.add_child(n)
	n.global_position = Mundo.no_chao(p.x, p.z) + Vector3(0, 0.1, 0)
	return n


## Tipo que combina com a época.
static func da_epoca() -> String:
	return ["fenda", "gelo", "fenda", "areia", "luz", "fenda", "fenda", "fenda"][Mundo.regiao]


static func _aro(dentro: float) -> Mesh:
	var k: String = "aro%.2f" % dentro
	if not _malha.has(k):
		if dentro > 0.0:
			var a := TorusMesh.new()
			a.inner_radius = dentro
			a.outer_radius = 1.0
			a.rings = 28
			a.ring_segments = 3
			_malha[k] = a
		else:
			var c := CylinderMesh.new()
			c.top_radius = 1.0
			c.bottom_radius = 1.0
			c.height = 0.03
			c.radial_segments = 28
			c.rings = 0
			_malha[k] = c
	return _malha[k] as Mesh


static func _espinhos(qual: String) -> Mesh:
	if not _malha.has(qual):
		var f := Forma.new()
		var r := RandomNumberGenerator.new()
		r.seed = 5
		var cor: Color = {"fenda": Color(0.2, 0.12, 0.3), "gelo": Color(0.36, 0.52, 0.68), "areia": Color(0.4, 0.3, 0.2)}[qual]
		var luz: Color = {"fenda": Color(0.6, 0.3, 1.0), "gelo": Color(0.5, 0.85, 1.0), "areia": Color(0.95, 0.6, 0.2)}[qual]
		for i in 9:
			var a: float = i * 2.4
			var d: float = 0.0 if i == 0 else 0.35 + 0.35 * (i % 3) / 2.0
			var alto: float = 2.6 if i == 0 else r.randf_range(1.0, 1.9)
			var p := Vector3(cos(a) * d, 0, sin(a) * d)
			f.osso(p, p * 1.5 + Vector3(0, alto, 0), 0.24 if i == 0 else 0.17, 0.015, cor.lightened(0.05 * (i % 3)))
			if i % 3 == 0:
				f.osso(p * 1.1 + Vector3(0, 0.1, 0.12), p * 1.45 + Vector3(0, alto * 0.8, 0.05), 0.05, 0.01, luz, Forma.BRILHO)
		_malha[qual] = f.malha()
	return _malha[qual] as Mesh


func _peca(m: Mesh, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = m
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	return mi


func _ready() -> void:
	var aro: MeshInstance3D = _peca(_aro(0.93), Mundo.luz(Color(0.95, 0.1, 0.05), 0.75, 0.9))
	aro.scale = Vector3(raio, 0.35, raio)
	_cheio = _peca(_aro(0.0), Mundo.luz(Color(0.9, 0.08, 0.06), 0.9, 0.34))
	if tipo == "luz":
		var c := CylinderMesh.new()
		c.top_radius = 0.75
		c.bottom_radius = 0.9
		c.height = 30.0
		c.radial_segments = 14
		c.rings = 0
		_corpo = _peca(c, Mundo.luz(Color(0.5, 0.8, 1.0), 1.6, 0.65))
		_corpo.position.y = 15.0
	else:
		_corpo = MeshInstance3D.new()
		_corpo.mesh = _espinhos(tipo)
		add_child(_corpo)
	_corpo.visible = false
	visible = false


func _physics_process(dt: float) -> void:
	t += dt
	visible = t > 0.0
	if t <= 0.0:
		return
	var k: float = clampf(t / tempo, 0.0, 1.0)
	if not _estourou:
		_cheio.scale = Vector3(raio * k, 1.0, raio * k)
		if k >= 1.0:
			_estoura()
		return
	var s: float = t - tempo
	var sai: float = smoothstep(0.0, 0.07, s) * (1.0 - smoothstep(0.45, 0.8, s))
	_corpo.scale = Vector3(sai, 1.0, sai) if tipo == "luz" else Vector3(raio * 0.75, maxf(0.01, sai), raio * 0.75)
	if s > 0.8:
		queue_free()


func _estoura() -> void:
	_estourou = true
	_corpo.visible = true
	_cheio.visible = false
	var h: Heroi = jogo.heroi
	var d := Vector2(h.global_position.x - global_position.x, h.global_position.z - global_position.z)
	if d.length() < raio + 0.12 and h.global_position.y - global_position.y < 1.7:
		h.recebe(2, global_position)
	Efeito.poeira(jogo, global_position, 7, 1.8)
	var longe: float = d.length()
	if longe < 16.0:
		Som.toca("quebra", -8.0 - longe * 0.4, 1.25)
		jogo.camera.treme(0.12)
