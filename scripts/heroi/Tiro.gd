class_name Tiro
extends Node3D
## Flecha ou bola de magia do herói. Procura o alvo de leve, para a mira ser fácil no toque.

var jogo: Jogo
var alvo: Sombra
var vel := Vector3.ZERO
var magia: bool = false
var atravessa: bool = false # flecha tripla passa por todos
var dano: int = 1
var alcance: float = 14.0
var _andou: float = 0.0
var _acertos: Array[Sombra] = []


static func solta(j: Jogo, de: Vector3, dir: Vector3, quem: Sombra, tipo_magia: bool, passa: bool = false) -> Tiro:
	var n := Tiro.new()
	n.jogo = j
	n.alvo = quem
	n.magia = tipo_magia
	n.atravessa = passa
	n.vel = dir.normalized() * (17.0 if tipo_magia else 27.0)
	n.alcance = 13.0 if tipo_magia else 16.0
	j.add_child(n)
	n.global_position = de
	n._aponta()
	return n


static func peito(s: Sombra) -> Vector3:
	return s.global_position + Vector3(0, 0.9 * s.tamanho, 0)


func _ready() -> void:
	var f := Forma.new()
	if magia:
		f.bola(0.2, Vector3.ZERO, Color(0.62, 0.22, 1.0), Vector3.ONE, Vector3.ZERO, Forma.BRILHO)
		for i in 5:
			var a: float = TAU * i / 5.0
			f.bola(0.06, Vector3(cos(a) * 0.24, sin(a) * 0.24, 0.05), Color(1.0, 0.4, 0.85), Vector3.ONE, Vector3.ZERO, Forma.BRILHO)
	else:
		Boneco.flecha(f, Vector3(0, 0, 0.4), Vector3(0, 0, -0.45))
	f.no(self, false)
	var luz := MeshInstance3D.new() # rastro
	var c := CylinderMesh.new()
	c.top_radius = 0.0
	c.bottom_radius = 0.2 if magia else 0.055
	c.height = 1.5 if magia else 2.0
	c.radial_segments = 8
	c.rings = 1
	luz.mesh = c
	luz.rotation_degrees.x = 90.0
	luz.position.z = c.height * 0.5
	luz.material_override = Mundo.luz(Boneco.VIOLETA if magia else Color(0.65, 0.85, 1.0), 1.0, 0.45)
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
	if magia:
		(get_child(0) as Node3D).rotation.z += dt * 12.0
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
			if magia:
				_explode()
				return
			jogo.heroi.acerta_de_longe(s, dano, vel.normalized() * 3.5)
			if not atravessa:
				_fim()
				return
	if jogo.jornada.bate(global_position - Vector3(0, 0.8, 0), Vector3.ZERO, 0.45, -1.0) and not atravessa:
		if magia:
			_explode()
		else:
			_fim()
		return
	var chao: float = Mundo.altura(global_position.x, global_position.z)
	if _andou > alcance or (chao > -20.0 and global_position.y < chao + 0.05):
		if magia:
			_explode()
		else:
			_fim()


func _explode() -> void:
	for s in jogo.sombras.duplicate(): # sem tipo: algum pode ter acabado de sumir
		if is_instance_valid(s) and s.viva() and (_acertos.has(s) or peito(s).distance_to(global_position) < 2.0 + 0.4 * s.tamanho):
			var d: Vector3 = s.global_position - global_position
			d.y = 0
			jogo.heroi.acerta_de_longe(s, dano, d.normalized() * 4.0 if not _acertos.has(s) else vel.normalized() * 4.0)
	Efeito.estouro(jogo, global_position, 1.9)
	Som.toca("estouro", -7.0)
	_fim()


func _fim() -> void:
	Efeito.faisca(jogo, global_position, Color(0.85, 0.55, 1.0) if magia else Color(0.8, 0.92, 1.0), 6)
	set_physics_process(false)
	queue_free()
