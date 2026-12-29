class_name Tiro
extends Node3D
## O que os heróis atiram: runa, bola de fogo e carta. Procura o alvo de leve, para a mira ser fácil no toque.

const VELOCIDADE: Dictionary = {"runa": 21.0, "fogo": 17.0, "carta": 23.0}

var jogo: Jogo
var alvo: Sombra
var vel := Vector3.ZERO
var tipo: String = "runa"
var naipe: int = 0        # da carta: 0 ouros, 1 copas, 2 espadas, 3 paus
var atravessa: bool = false # passa por todos
var dano: int = 1
var estoura: float = 0.0  # raio da explosão
var alcance: float = 14.0
var _cor := Color.WHITE
var _andou: float = 0.0
var _acertos: Array[Sombra] = []


static func solta(j: Jogo, de: Vector3, dir: Vector3, quem: Sombra, qual: String, n: int = 0) -> Tiro:
	var t := Tiro.new()
	t.jogo = j
	t.alvo = quem
	t.tipo = qual
	t.naipe = n
	t.vel = dir.normalized() * float(VELOCIDADE[qual])
	if qual == "fogo":
		t.estoura = 2.0
	j.add_child(t)
	t.global_position = de
	t._aponta()
	return t


static func peito(s: Sombra) -> Vector3:
	return s.global_position + Vector3(0, 0.9 * s.tamanho, 0)


func _ready() -> void:
	match tipo:
		"runa":
			_cor = Multi.JADE
			var c := Multi.circulo(self, 1, 0.75, Multi.JADE, 5.0)
			c.position.z = 0.05
			var f := Forma.new()
			Multi.runa(f, randi() % 8, Vector3.ZERO, 0.17, Multi.AMBAR.lerp(Color.WHITE, 0.35))
			f.no(self, false)
			Multi.halo(self, Vector3.ZERO, 1.1, Multi.JADE, 0.6)
		"fogo":
			_cor = Color(1.0, 0.5, 0.1)
			var f := Forma.new()
			f.bola(0.17, Vector3.ZERO, Color(1.0, 0.75, 0.25), Vector3.ONE, Vector3.ZERO, Forma.BRILHO)
			f.no(self, false)
			for i in 3: # as chamas ficam para trás
				Multi.chama(self, Vector3(0, 0, -0.18), 0.75 - 0.12 * i, 1.35 - 0.2 * i, i * 2.7 + randf() * 5.0, Vector3(90, 0, 0))
			Multi.halo(self, Vector3.ZERO, 1.7, Color(1.0, 0.4, 0.08), 0.7)
		"carta":
			_cor = Multi.ROSA if naipe < 2 else Multi.CIANO
			Multi.carta(self, naipe, Vector3.ZERO, Vector3(-90, 0, 0), 2.1)
	var luz := MeshInstance3D.new() # rastro
	var c := CylinderMesh.new()
	c.top_radius = 0.0
	c.bottom_radius = 0.14
	c.height = 1.5
	c.radial_segments = 8
	c.rings = 1
	luz.mesh = c
	luz.rotation_degrees.x = 90.0
	luz.position.z = c.height * 0.5
	luz.material_override = Mundo.luz(_cor, 0.8, 0.35)
	luz.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(luz)


func _aponta() -> void:
	if vel.cross(Vector3.UP).length() > 0.1:
		look_at(global_position + vel, Vector3.UP)


func _physics_process(dt: float) -> void:
	var tem: bool = is_instance_valid(alvo) and alvo.viva() and not _acertos.has(alvo)
	if tem:
		var quer: Vector3 = (peito(alvo) - global_position).normalized() * vel.length()
		if vel.dot(quer) > 0.0: # não faz curva para trás
			vel = vel.lerp(quer, 1.0 - exp(-9.0 * dt)).normalized() * quer.length()
	_aponta()
	if tipo == "carta": # gira como um disco
		(get_child(0) as Node3D).rotation = Vector3(-PI / 2, 0, 0)
		(get_child(0) as Node3D).rotate_y(_andou * 1.6)
	var antes: Vector3 = global_position
	global_position += vel * dt
	_andou += vel.length() * dt
	for s in jogo.sombras.duplicate(): # sem tipo: algum pode ter acabado de sumir
		if not is_instance_valid(s) or not s.viva() or _acertos.has(s):
			continue
		var c: Vector3 = peito(s)
		var perto: Vector3 = Geometry3D.get_closest_point_to_segment(c, antes, global_position) - c
		if absf(perto.y) < 0.9 + 0.7 * s.tamanho and Vector2(perto.x, perto.z).length() < 0.35 + 0.5 * s.tamanho:
			_acertos.append(s)
			if estoura > 0.0:
				_fim()
				return
			jogo.heroi.acerta_de_longe(s, dano, vel.normalized() * 3.5)
			if not atravessa:
				_fim()
				return
	if jogo.jornada.bate(global_position - Vector3(0, 0.8, 0), Vector3.ZERO, 0.45, -1.0) and not atravessa:
		_fim()
		return
	var chao: float = Mundo.altura(global_position.x, global_position.z)
	if _andou > alcance or (chao > -20.0 and global_position.y < chao + 0.05):
		_fim()


func _fim() -> void:
	if estoura > 0.0:
		for s in jogo.sombras.duplicate(): # sem tipo: algum pode ter acabado de sumir
			if is_instance_valid(s) and s.viva() and (_acertos.has(s) or peito(s).distance_to(global_position) < estoura + 0.4 * s.tamanho):
				var d: Vector3 = s.global_position - global_position
				d.y = 0
				jogo.heroi.acerta_de_longe(s, dano, d.normalized() * 4.0 if not _acertos.has(s) else vel.normalized() * 4.0)
		Efeito.estouro(jogo, global_position, estoura * 0.95, _cor)
		Som.toca("estouro", -7.0)
	if tipo == "carta" and naipe == 3: # paus: raízes de luz prendem quem está perto
		Efeito.rachadura(jogo, global_position, Multi.CIANO)
		Som.toca("selo", -4.0, 1.3)
		for s in jogo.sombras:
			if is_instance_valid(s) and s.viva() and s.global_position.distance_to(global_position) < 4.5:
				s.cega()
	Efeito.faisca(jogo, global_position, _cor, 8)
	set_physics_process(false)
	queue_free()
