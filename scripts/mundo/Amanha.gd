class_name Amanha
extends Node3D
## Parte 5 em ação: drones, Núcleos do Tempo atrás de barreiras, ponte de luz, trânsito voador e o Guardião.

const BARREIRA: int = 4 # camada de colisão que o Impulso Cometa atravessa
const CUPULA: int = 8 # fecha a arena até a ponte existir
const RAIO: float = 3.3
var jogo: Jogo
var nucleos: Array[Node3D] = []
var _barreiras: Dictionary = {} # índice -> nó
var _cupula: Node3D
var _carros: Array[Node3D] = []
var _estatua: Boneco
var _dica: float = 0.0


func monta(mortas: int) -> void:
	for i in 6: # dois drones por núcleo
		if mortas & (1 << i):
			continue
		var c: Vector3 = Futuro.nucleo(i / 2)
		var s := Drone.new()
		s.jogo = jogo
		s.indice = i
		s.tamanho = 1.45 if i == 5 else 1.0
		s.vida = 8 if i == 5 else 4
		s.position = Mundo.no_chao(c.x + (5.4 if i % 2 == 0 else -5.4), c.z + 1.5)
		s.rotation.y = PI
		s.centro = c
		jogo.add_child(s)
		jogo.sombras.append(s)
	for i in 3:
		_faz_nucleo(i)
	if jogo.fase < Jogo.GUARDIAO:
		_cupula = parede(self, Vector3(0, 3, Futuro.ARENA.y), 17.9, 14.0, CUPULA, Futuro.ROSA)
	else:
		_ergue_ponte(false)
	if jogo.fase < Jogo.FIM_FUTURO:
		var g := Guardiao.new()
		g.jogo = jogo
		g.position = Mundo.no_chao(Futuro.ARENA.x, Futuro.ARENA.y)
		g.rotation.y = PI
		jogo.add_child(g)
		jogo.sombras.append(g)
		jogo.chefe = g
	# holograma na praça: a lenda de quem venceu a Rainha
	_estatua = Boneco.new()
	add_child(_estatua)
	_estatua.monta(jogo.heroi.quem)
	_estatua.scale = Vector3.ONE * 1.7
	_estatua.position = Mundo.no_chao(Futuro.PRACA.x, Futuro.PRACA.y) + Vector3(0, 0.95, 0)
	for n in _estatua.find_children("*", "MeshInstance3D", true, false):
		(n as MeshInstance3D).material_override = Mundo.luz(Color(0.12, 0.55, 1.0), 0.6, 0.2)
		(n as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in 9: # trânsito voador
		var f := Forma.new()
		var cor: Color = [Futuro.CIANO, Futuro.ROSA, Color(1.0, 0.8, 0.3)][i % 3]
		f.bola(1.0, Vector3.ZERO, Futuro.BRANCO.lerp(cor, 0.4), Vector3(0.9, 0.55, 2.0))
		f.bola(0.6, Vector3(0, 0.4, -0.2), Color(0.3, 0.5, 0.8), Vector3(0.9, 0.7, 1.5), Vector3.ZERO, Forma.METAL)
		f.osso(Vector3(0, 0, 1.8), Vector3(0, 0, 7.0), 0.3, 0.02, cor, Forma.BRILHO)
		var n := Node3D.new()
		add_child(n)
		f.no(n, false)
		_carros.append(n)


## Parede de energia redonda (só visual + colisão em segmentos).
static func parede(pai: Node3D, c: Vector3, r: float, alto: float, camada: int, cor: Color) -> Node3D:
	var n := Node3D.new()
	pai.add_child(n)
	n.position = c
	var m := CylinderMesh.new()
	m.top_radius = r
	m.bottom_radius = r
	m.height = alto
	m.cap_top = false
	m.cap_bottom = false
	m.radial_segments = 24
	m.rings = 1
	var mi := MeshInstance3D.new()
	mi.mesh = m
	mi.position.y = alto * 0.5
	mi.material_override = Mundo.luz(cor, 0.9, 0.2)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(mi)
	var f := Forma.new()
	for k in 3:
		f.anel(r - 0.06, r + 0.06, Vector3(0, 0.12 + k * alto * 0.33, 0), cor, Vector3.ZERO, Forma.BRILHO)
	f.no(n, false)
	var corpo := StaticBody3D.new()
	corpo.collision_layer = camada
	corpo.collision_mask = 0
	n.add_child(corpo)
	for i in 24:
		var a: float = TAU * i / 24.0
		var cs := CollisionShape3D.new()
		var b := BoxShape3D.new()
		b.size = Vector3(TAU * r / 24.0 * 1.15, 90.0, 0.2)
		cs.shape = b
		cs.position = Vector3(sin(a) * r, 40.0, cos(a) * r)
		cs.rotation.y = a
		corpo.add_child(cs)
	return n


func _faz_nucleo(i: int) -> void:
	var c: Vector3 = Futuro.nucleo(i)
	var feito: bool = jogo.nucleos & (1 << i) != 0
	var n := Node3D.new()
	add_child(n)
	n.position = c
	n.set_meta("nome", "Núcleo do Tempo")
	n.set_meta("acao", "LIGAR")
	n.set_meta("i", i)
	nucleos.append(n)
	var f := Forma.new()
	f.cil(1.0, 0.75, 0.7, Vector3(0, 0.35, 0), Futuro.BRANCO.darkened(0.15), Vector3.ZERO, Forma.METAL, 16)
	f.anel(0.62, 0.8, Vector3(0, 0.72, 0), Futuro.CIANO, Vector3.ZERO, Forma.BRILHO)
	for k in 3:
		var a: float = TAU * k / 3.0
		f.osso(Vector3(cos(a) * 0.85, 0.5, sin(a) * 0.85), Vector3(cos(a) * 1.05, 2.0, sin(a) * 1.05), 0.12, 0.07, Futuro.ROXO)
		f.osso(Vector3(cos(a) * 1.05, 2.0, sin(a) * 1.05), Vector3(cos(a) * 0.6, 2.9, sin(a) * 0.6), 0.07, 0.03, Futuro.ROXO)
	f.no(n)
	var g := Node3D.new() # ampulheta que gira
	g.name = "Miolo"
	n.add_child(g)
	g.position.y = 1.8
	f = Forma.new()
	f.cil(0.45, 0.05, 0.55, Vector3(0, -0.28, 0), Color(0.35, 0.95, 1.0), Vector3.ZERO, Forma.BRILHO, 6)
	f.cil(0.05, 0.45, 0.55, Vector3(0, 0.28, 0), Color(0.7, 0.98, 1.0), Vector3.ZERO, Forma.BRILHO, 6)
	f.anel(0.62, 0.72, Vector3.ZERO, Boneco.LATAO, Vector3(90, 0, 0), Forma.METAL)
	f.no(g)
	jogo.mundo._cilindro(c.x, c.z, 1.0, 5.0)
	if feito:
		raio_de_luz(n)
	else:
		_barreiras[i] = parede(self, c, RAIO, 7.0, BARREIRA, Color(0.7, 0.35, 1.0))


static func raio_de_luz(n: Node3D, cor: Color = Futuro.CIANO) -> void:
	var c := CylinderMesh.new()
	c.top_radius = 0.4
	c.bottom_radius = 0.4
	c.height = 60.0
	c.radial_segments = 10
	var mi := MeshInstance3D.new()
	mi.mesh = c
	mi.position.y = 32.0
	mi.material_override = Mundo.luz(cor, 1.1, 0.35)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(mi)


func ligados() -> int:
	var q: int = 0
	for i in 3:
		q += 1 if jogo.nucleos & (1 << i) else 0
	return q


## Núcleo desligado mais perto do herói.
func proximo() -> Node3D:
	var m: Node3D = null
	for n in nucleos:
		if jogo.nucleos & (1 << int(n.get_meta("i"))):
			continue
		if m == null or n.position.distance_to(jogo.heroi.global_position) < m.position.distance_to(jogo.heroi.global_position):
			m = n
	return m


func guardas(i: int) -> bool:
	for s in jogo.sombras:
		if is_instance_valid(s) and s.viva() and s.nome_chefe == "" and s.indice / 2 == i:
			return true
	return false


func anima(dt: float) -> void:
	_dica -= dt
	var t: float = Time.get_ticks_msec() * 0.001
	for n in nucleos:
		var g := n.get_node("Miolo") as Node3D
		var ligado: bool = jogo.nucleos & (1 << int(n.get_meta("i"))) != 0
		g.rotation = Vector3(0, t * 1.2, t * 2.0 if ligado else 0.5)
		g.position.y = 1.8 + 0.12 * sin(t * 2.0)
	_estatua.anima(dt, 0.0, true, 0.0, "vitoria")
	_estatua.rotation.y = PI + sin(t * 0.3) * 0.5
	for i in _carros.size():
		var a: float = t * (0.06 + 0.008 * (i % 4)) * (1.0 if i % 2 == 0 else -1.0) + i * 0.7
		var r: float = 74.0 + 9.0 * (i % 5)
		var ant: Vector3 = _carros[i].position
		_carros[i].position = Vector3(cos(a) * r, 14.0 + 6.0 * (i % 4) + sin(t + i), -20 + sin(a) * r)
		var v: Vector3 = _carros[i].position - ant
		if v.length() > 0.001:
			_carros[i].rotation.y = atan2(-v.x, -v.z)
	var h: Heroi = jogo.heroi
	if jogo.fase != Jogo.NUCLEOS or jogo.estado != "jogo" or h.vida <= 0:
		return
	var p: Node3D = proximo()
	if p == null or absf(h.global_position.y - p.position.y) > 2.5:
		return
	var i: int = p.get_meta("i")
	var d: float = Vector2(h.global_position.x - p.position.x, h.global_position.z - p.position.z).length()
	if d < RAIO - 0.2:
		if guardas(i):
			_avisa("Vença os drones desta ilha primeiro!")
		elif jogo.perto_de == null:
			jogo.perto_de = p
			if Controle.usou("falar"):
				_liga(i, p)
	elif d < RAIO + 1.6:
		_avisa("PULE e aperte ROLAR no ar para atravessar!")


func _avisa(texto: String) -> void:
	if _dica <= 0.0:
		_dica = 4.5
		jogo.hud.avisa(texto, 2.4)


func _liga(i: int, n: Node3D) -> void:
	jogo.nucleos |= 1 << i
	jogo.perto_de = null
	(_barreiras[i] as Node3D).queue_free()
	_barreiras.erase(i)
	raio_de_luz(n)
	Som.toca("nucleo")
	Efeito.faisca(jogo, n.position + Vector3(0, 1.8, 0), Futuro.CIANO, 46)
	jogo.camera.treme(0.25)
	jogo.heroi.cura(2)
	jogo.cacos = ligados()
	if jogo.cacos < 3:
		jogo.hud.avisa("Núcleo ligado!  %d de 3" % jogo.cacos, 2.4)
		jogo._atualiza_objetivo()
		jogo._grava()
		return
	jogo.fase = Jogo.GUARDIAO
	jogo._atualiza_objetivo()
	jogo._grava()
	_ergue_ponte(true)
	if _cupula != null:
		_cupula.queue_free()
		_cupula = null
	jogo._fala([["Pet", "Os três núcleos estão ligados. Olhe lá: uma ponte de luz. Dá para pisar nela."],
		["Pet", "Ela sai da ilha mais alta, ao norte, e vai até a arena do Guardião."],
		["Pet", "Os ponteiros dele são raios que giram. PULE por cima, ou atravesse com o Impulso. Quando ele esquentar demais, ATAQUE!"]])


func _ergue_ponte(festa: bool) -> void:
	Futuro.ponte = true
	var n := Node3D.new()
	add_child(n)
	var a := Vector3(0, 5.0, -35.6)
	var b := Vector3(0, 3.0, -51.4)
	var f := Forma.new()
	for i in 16:
		var p: Vector3 = a.lerp(b, (i + 0.5) / 16.0)
		f.caixa(Vector3(3.6, 0.1, 0.8), p - Vector3(0, 0.05, 0), Futuro.CIANO.lerp(Color(0.6, 0.5, 1.0), i / 15.0).darkened(0.25), Vector3(-rad_to_deg(atan2(2.0, 15.8)), 0, 0), 0.0, Forma.BRILHO)
		for sx: float in [-1.0, 1.0]:
			f.bola(0.12, p + Vector3(sx * 1.85, 0.45 + 0.1 * (i % 2), 0), Futuro.ROSA, Vector3.ONE, Vector3.ZERO, Forma.BRILHO)
	f.no(n, false)
	var corpo := StaticBody3D.new()
	n.add_child(corpo)
	var cs := CollisionShape3D.new()
	var s := BoxShape3D.new()
	s.size = Vector3(3.8, 0.6, a.distance_to(b) + 0.6)
	cs.shape = s
	corpo.add_child(cs)
	cs.transform = Transform3D(Basis.looking_at(b - a), (a + b) * 0.5 - Vector3(0, 0.3, 0))
	if festa:
		Som.toca("sol", 0.0, 0.8)
		n.scale = Vector3(0.02, 1, 1)
		create_tween().tween_property(n, "scale", Vector3.ONE, 1.0).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
